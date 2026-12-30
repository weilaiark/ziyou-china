#!/usr/bin/env python3
"""Real connection test on the CI runner (called by ziyou-core.sh test).

  official sing-box (servers, one inbound per protocol we sell)
        ^  node traffic
  Concord core (the app's core, run headless with the profile our Dart code
  builds from the mock panel subscription: DIRECT panel rules, xb-tunnel,
  China DNS patch)  <- curl via mixed port / tunnel port / DNS listener
        v
  origin test server on 203.0.113.10 (HTTP / HTTPS / bulk download)

Writes $SHOTS/qa-core.md (pass/fail table) and keeps all logs in $WORK.
Exit 0 when every required check passed, 1 otherwise.
"""
import base64
import json
import os
import re
import secrets
import shutil
import socket
import ssl
import struct
import subprocess
import sys
import threading
import time
import urllib.parse
import urllib.request
import uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = os.getcwd()
WORK = os.environ.get("CORE_WORK") or os.path.join(os.environ.get("RUNNER_TEMP", "/tmp"), "core-test")
SHOTS = os.environ.get("SHOTS_DIR") or os.path.join(os.environ.get("RUNNER_TEMP", "/tmp"), "ziyou-logs", "shots")
CONCORD = os.environ["CONCORD_BIN"]
CONCORD_KIND = os.environ.get("CONCORD_KIND", "?")
SINGBOX = os.environ["SINGBOX_BIN"]
ORIGIN_IP = os.environ.get("CORE_ORIGIN_IP", "203.0.113.10")  # TEST-NET-3 alias on lo: not LAN, not CN, so rules send it to the node
HTTP_PORT, HTTPS_PORT, HS_PORT = 18080, 18444, 18443
MOCK_PORT = 8787
MIXED, CTRL, DNS_PORT, TUNNEL = 17890, 19090, 11053, 24680
SECRET = secrets.token_hex(8)
BLOB_MB = int(os.environ.get("CORE_BLOB_MB", "50"))
os.makedirs(WORK, exist_ok=True)
os.makedirs(SHOTS, exist_ok=True)
LOG = open(os.path.join(WORK, "core-test.log"), "a", buffering=1)


def log(*a):
    msg = " ".join(str(x) for x in a)
    print(msg, flush=True)
    LOG.write(msg + "\n")


def sh(cmd, check=True, **kw):
    log("$", cmd if isinstance(cmd, str) else " ".join(cmd))
    r = subprocess.run(cmd, shell=isinstance(cmd, str), capture_output=True, text=True, **kw)
    if r.stdout.strip():
        log(r.stdout.strip()[-3000:])
    if r.stderr.strip():
        log(r.stderr.strip()[-3000:])
    if check and r.returncode != 0:
        raise RuntimeError(f"command failed ({r.returncode})")
    return r


# --------------------------------------------------------------- origin server
REQS = []  # (path, client, header X-QA)


class Origin(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, *a):
        pass

    def do_GET(self):
        REQS.append((self.path, self.client_address[0], self.headers.get("X-QA", "")))
        if self.path.startswith("/generate_204"):
            self.send_response(204)
            self.send_header("Content-Length", "0")
            self.end_headers()
            return
        m = re.match(r"^/blob/(\d+)$", self.path)
        if m:
            n = int(m.group(1)) * 1024 * 1024
            self.send_response(200)
            self.send_header("Content-Type", "application/octet-stream")
            self.send_header("Content-Length", str(n))
            self.end_headers()
            chunk = os.urandom(64 * 1024)
            sent = 0
            try:
                while sent < n:
                    k = min(len(chunk), n - sent)
                    self.wfile.write(chunk[:k])
                    sent += k
            except (BrokenPipeError, ConnectionResetError):
                pass
            return
        body = f"pong {self.headers.get('X-QA', '')}\n".encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


def serve(addr, tls_ctx=None):
    srv = ThreadingHTTPServer(addr, Origin)
    srv.daemon_threads = True
    if tls_ctx:
        srv.socket = tls_ctx.wrap_socket(srv.socket, server_side=True)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return srv


# ------------------------------------------------------------------ helpers
def curl(args, timeout=30):
    r = subprocess.run(["curl", "-sS", "--max-time", str(timeout)] + args,
                       capture_output=True, text=True)
    return r.returncode, r.stdout, r.stderr.strip()


def api(method, path, body=None, timeout=15):
    req = urllib.request.Request(f"http://127.0.0.1:{CTRL}{path}", method=method,
                                 headers={"Authorization": f"Bearer {SECRET}",
                                          "Content-Type": "application/json"},
                                 data=json.dumps(body).encode() if body is not None else None)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        t = r.read().decode() or "{}"
        return r.status, json.loads(t) if t.strip().startswith(("{", "[")) else t


def q(s):
    return urllib.parse.quote(s, safe="")


def dns_query(name, server=("127.0.0.1", DNS_PORT), timeout=6):
    tid = secrets.randbits(16)
    qname = b"".join(bytes([len(p)]) + p.encode() for p in name.split(".")) + b"\0"
    pkt = struct.pack(">HHHHHH", tid, 0x0100, 1, 0, 0, 0) + qname + struct.pack(">HH", 1, 1)
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.settimeout(timeout)
    try:
        s.sendto(pkt, server)
        data, _ = s.recvfrom(4096)
    finally:
        s.close()
    an = struct.unpack(">H", data[6:8])[0]
    rcode = data[3] & 0xF
    i = 12 + len(qname) + 4
    ips = []
    for _ in range(an):
        if data[i] & 0xC0 == 0xC0:
            i += 2
        else:
            while data[i]:
                i += data[i] + 1
            i += 1
        typ, _cls, _ttl, ln = struct.unpack(">HHIH", data[i:i + 10])
        i += 10
        if typ == 1 and ln == 4:
            ips.append(socket.inet_ntoa(data[i:i + 4]))
        i += ln
    return rcode, ips


def wait_port(port, host="127.0.0.1", secs=30, udp=False):
    end = time.time() + secs
    while time.time() < end:
        try:
            with socket.create_connection((host, port), timeout=1):
                return True
        except OSError:
            time.sleep(0.3)
    return False


class SingLog:
    """Counts sing-box 'inbound connection to <dst>' lines per inbound tag."""

    def __init__(self, path):
        self.path = path

    def text(self):
        try:
            return open(self.path, encoding="utf-8", errors="replace").read()
        except FileNotFoundError:
            return ""

    def count(self, tag, dst):
        pat = re.compile(r"\[" + re.escape(tag) + r"\][^\n]*connection to " + re.escape(dst))
        return len(pat.findall(self.text()))

    def mentions(self, needle):
        return needle in self.text()


class XrayLog(SingLog):
    """Xray access log: 'from <src> accepted tcp:<dst> [<tag> -> direct]'."""

    def count(self, tag, dst):
        pat = re.compile(r"accepted tcp:" + re.escape(dst) + r" \[" + re.escape(tag) + r"\b")
        return len(pat.findall(self.text()))


class AnyLog:
    def __init__(self, *logs):
        self.logs = logs

    def text(self):
        return "".join(x.text() for x in self.logs)

    def count(self, tag, dst):
        return sum(x.count(tag, dst) for x in self.logs)

    def mentions(self, needle):
        return any(x.mentions(needle) for x in self.logs)


# --------------------------------------------------------------- the test
def main():
    results = []  # rows for the table
    notes = []
    t0 = time.time()

    # 0. addresses, certificates
    sh(f"sudo ip addr add {ORIGIN_IP}/32 dev lo", check=False)
    cert, key = os.path.join(WORK, "node.crt"), os.path.join(WORK, "node.key")
    sh(["openssl", "req", "-x509", "-newkey", "ec", "-pkeyopt", "ec_paramgen_curve:prime256v1",
        "-nodes", "-days", "3", "-subj", "/CN=node.qa.test", "-keyout", key, "-out", cert,
        "-addext", "subjectAltName=DNS:node.qa.test,DNS:reality.qa.test,IP:" + ORIGIN_IP])
    tls = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    tls.load_cert_chain(cert, key)
    serve((ORIGIN_IP, HTTP_PORT))
    serve((ORIGIN_IP, HTTPS_PORT), tls)

    # 1. sing-box servers
    kp = sh([SINGBOX, "generate", "reality-keypair"]).stdout
    priv = re.search(r"PrivateKey:\s*(\S+)", kp).group(1)
    pub = re.search(r"PublicKey:\s*(\S+)", kp).group(1)
    sid = secrets.token_hex(8)
    uid = str(uuid.uuid4())
    pw = secrets.token_hex(12)
    ss2022 = base64.b64encode(os.urandom(32)).decode()
    tls_in = {"enabled": True, "server_name": "node.qa.test", "certificate_path": cert, "key_path": key}
    protos = [
        # (label, sing-box inbound, clash node)
        ("Shadowsocks 2022 (2022-blake3-aes-256-gcm)",
         {"type": "shadowsocks", "tag": "ss2022-in", "listen_port": 21001,
          "method": "2022-blake3-aes-256-gcm", "password": ss2022},
         {"type": "ss", "port": 21001, "cipher": "2022-blake3-aes-256-gcm", "password": ss2022, "udp": True}),
        ("Shadowsocks aes-256-gcm",
         {"type": "shadowsocks", "tag": "ssaes-in", "listen_port": 21002,
          "method": "aes-256-gcm", "password": pw},
         {"type": "ss", "port": 21002, "cipher": "aes-256-gcm", "password": pw, "udp": True}),
        ("VMess (tcp, aead)",
         {"type": "vmess", "tag": "vmess-in", "listen_port": 21003, "users": [{"uuid": uid, "alterId": 0}]},
         {"type": "vmess", "port": 21003, "uuid": uid, "alterId": 0, "cipher": "auto", "udp": True}),
        ("VLESS + REALITY + Vision",
         {"type": "vless", "tag": "reality-in", "listen_port": 21004,
          "users": [{"uuid": uid, "flow": "xtls-rprx-vision"}],
          "tls": {"enabled": True, "server_name": "reality.qa.test",
                  "reality": {"enabled": True,
                              "handshake": {"server": "127.0.0.1", "server_port": HS_PORT},
                              "private_key": priv, "short_id": [sid]}}},
         {"type": "vless", "port": 21004, "uuid": uid, "network": "tcp", "tls": True, "udp": True,
          "flow": "xtls-rprx-vision", "servername": "reality.qa.test", "client-fingerprint": "chrome",
          "reality-opts": {"public-key": pub, "short-id": sid}}),
        ("Trojan (TLS)",
         {"type": "trojan", "tag": "trojan-in", "listen_port": 21005, "users": [{"password": pw}],
          "tls": tls_in},
         {"type": "trojan", "port": 21005, "password": pw, "sni": "node.qa.test",
          "skip-cert-verify": True, "udp": True}),
        ("Hysteria2",
         {"type": "hysteria2", "tag": "hy2-in", "listen_port": 21006, "users": [{"password": pw}],
          "tls": dict(tls_in, alpn=["h3"])},
         {"type": "hysteria2", "port": 21006, "password": pw, "sni": "node.qa.test",
          "skip-cert-verify": True}),
        ("TUIC v5",
         {"type": "tuic", "tag": "tuic-in", "listen_port": 21007,
          "users": [{"uuid": uid, "password": pw}], "congestion_control": "bbr",
          "tls": dict(tls_in, alpn=["h3"])},
         {"type": "tuic", "port": 21007, "uuid": uid, "password": pw, "sni": "node.qa.test",
          "skip-cert-verify": True, "alpn": ["h3"], "congestion-controller": "bbr",
          "udp-relay-mode": "native"}),
        ("AnyTLS",
         {"type": "anytls", "tag": "anytls-in", "listen_port": 21008, "users": [{"password": pw}],
          "tls": tls_in},
         {"type": "anytls", "port": 21008, "password": pw, "sni": "node.qa.test",
          "skip-cert-verify": True, "client-fingerprint": "chrome", "udp": True}),
    ]
    xray_bin = os.environ.get("XRAY_BIN")
    if xray_bin:
        # Xray is the reference REALITY server; most Xboard REALITY nodes run it.
        protos.insert(4, (
            "VLESS + REALITY + Vision (Xray server)",
            {"type": "vless", "tag": "xray-reality-in", "listen_port": 21009, "server": "xray"},
            {"type": "vless", "port": 21009, "uuid": uid, "network": "tcp", "tls": True, "udp": True,
             "flow": "xtls-rprx-vision", "servername": "reality.qa.test", "client-fingerprint": "chrome",
             "reality-opts": {"public-key": pub, "short-id": sid}}))
    only = [x for x in os.environ.get("CORE_ONLY", "").split(",") if x]
    if only:
        protos = [p for p in protos if p[1]["tag"] in only]
    fp = os.environ.get("CORE_REALITY_FP")
    if fp:
        for p in protos:
            if "reality" in p[1]["tag"]:
                p[2]["client-fingerprint"] = fp
    inbounds, nodes = [], []
    for label, inb, node in protos:
        inb = dict(inb, listen="127.0.0.1")
        if inb.get("server") != "xray":
            inbounds.append(inb)
        nodes.append(dict({"name": "QA " + inb["tag"].replace("-in", ""), "server": "127.0.0.1"}, **node))
    # REALITY handshake target: a Go TLS server (sing-box http inbound). A
    # Python/OpenSSL target makes both REALITY servers reject the handshake.
    inbounds.append({"type": "http", "tag": "hs-target", "listen": "127.0.0.1", "listen_port": HS_PORT,
                     "tls": dict(tls_in, server_name="reality.qa.test")})
    sb_cfg = {"log": {"level": "info", "timestamp": True},
              "inbounds": inbounds, "outbounds": [{"type": "direct", "tag": "direct"}]}
    sb_path = os.path.join(WORK, "sing-box.json")
    json.dump(sb_cfg, open(sb_path, "w"), indent=1)
    sh([SINGBOX, "check", "-c", sb_path])
    sb_log_path = os.path.join(WORK, "sing-box.log")
    sb = subprocess.Popen([SINGBOX, "run", "-c", sb_path], stdout=open(sb_log_path, "w"),
                          stderr=subprocess.STDOUT)
    sing = SingLog(sb_log_path)
    procs = [sb]
    if xray_bin and any(p[1].get("server") == "xray" for p in protos):
        xr_access = os.path.join(WORK, "xray-access.log")
        xr_cfg = {"log": {"loglevel": os.environ.get("CORE_XRAY_LOGLEVEL", "info"), "access": xr_access},
                  "inbounds": [{"tag": "xray-reality-in", "listen": "127.0.0.1", "port": 21009,
                                "protocol": "vless",
                                "settings": {"clients": [{"id": uid, "flow": "xtls-rprx-vision"}],
                                             "decryption": "none"},
                                "streamSettings": {"network": "tcp", "security": "reality",
                                                   "realitySettings": {
                                                       "target": f"127.0.0.1:{HS_PORT}",
                                                       "dest": f"127.0.0.1:{HS_PORT}",
                                                       "serverNames": ["reality.qa.test"],
                                                       "privateKey": priv, "shortIds": [sid]}}}],
                  # Xray >= 26.11 blocks private/reserved targets by default.
                  "outbounds": [{"protocol": "freedom", "tag": "direct",
                                 "settings": {"firewall": [{"action": "allow",
                                                            "ip": [ORIGIN_IP, "127.0.0.1"]}]}}]}
        xr_path = os.path.join(WORK, "xray.json")
        json.dump(xr_cfg, open(xr_path, "w"), indent=1)
        xr = subprocess.Popen([xray_bin, "run", "-c", xr_path],
                              stdout=open(os.path.join(WORK, "xray.log"), "w"), stderr=subprocess.STDOUT)
        procs.append(xr)
        wait_port(21009, secs=15)
        sing = AnyLog(sing, XrayLog(xr_access))
    for inb in inbounds:
        if inb["type"] not in ("hysteria2", "tuic"):
            wait_port(inb["listen_port"], secs=15)
    time.sleep(1)
    if sb.poll() is not None:
        log(open(sb_log_path).read())
        raise RuntimeError("sing-box exited")

    # 2. mock panel with these nodes -> login -> subscription (as the app does)
    nodes_path = os.path.join(WORK, "test-nodes.json")
    json.dump(nodes, open(nodes_path, "w"), ensure_ascii=False, indent=1)
    mock_log = open(os.path.join(WORK, "mock.log"), "w")
    mock = subprocess.Popen([sys.executable, "tools/mock_xboard/mock_xboard.py", "--host", "127.0.0.1",
                             "--port", str(MOCK_PORT), "--quiet", "--test-nodes", nodes_path,
                             "--test-url", f"http://{ORIGIN_IP}:{HTTP_PORT}/generate_204"],
                            stdout=mock_log, stderr=subprocess.STDOUT)
    wait_port(MOCK_PORT, secs=20)
    base = f"http://127.0.0.1:{MOCK_PORT}/api/v1"
    req = urllib.request.Request(base + "/passport/auth/login", method="POST",
                                 data=json.dumps({"email": "demo@example.com", "password": "12345678"}).encode(),
                                 headers={"Content-Type": "application/json"})
    auth = json.load(urllib.request.urlopen(req, timeout=10))["data"]["auth_data"]
    req = urllib.request.Request(base + "/user/getSubscribe", headers={"Authorization": auth})
    sub_url = json.load(urllib.request.urlopen(req, timeout=10))["data"]["subscribe_url"]
    sub_url = re.sub(r"^https?://[^/]+", f"http://127.0.0.1:{MOCK_PORT}", sub_url)
    sub_in = os.path.join(WORK, "subscription.yaml")
    with urllib.request.urlopen(sub_url + ("&" if "?" in sub_url else "?") + "flag=meta", timeout=10) as r:
        open(sub_in, "wb").write(r.read())
    results.append(("panel", "login + subscription download (mock Xboard)", True,
                    f"{len(nodes)} nodes"))

    # 3. the app's own rewriting (Dart, same calls as syncSubscription)
    app_cfg = os.path.join(WORK, "app-profile.yaml")
    env = dict(os.environ, QA_SUB_IN=sub_in, QA_SUB_OUT=app_cfg, QA_TUNNEL_PORT=str(TUNNEL))
    r = sh(["flutter", "test", "test/xboard_core/core_config_test.dart", "-r", "expanded"],
           check=False, env=env)
    if r.returncode != 0 or not os.path.exists(app_cfg):
        results.append(("app", "flclash_bridge profile rewrite (Dart)", False, "flutter test failed"))
        return finish(results, notes, t0)
    meta = json.load(open(app_cfg + ".json"))
    results.append(("app", "flclash_bridge profile rewrite (Dart)", True,
                    f"main group {meta['mainGroup']}, own hosts {', '.join(meta['ownHosts'])}, "
                    f"DNS patched {meta['dnsPatched']}"))
    group = meta["mainGroup"]
    panel_host = urllib.parse.urlparse("https://" + meta["ownHosts"][0]).hostname if meta["ownHosts"] else None

    # 4. what FlClash adds when it runs the profile (ports, controller, DNS
    #    listener) + a hosts entry so the panel domain reaches the local mock.
    text = open(app_cfg, encoding="utf-8").read()
    out, skip = [], False
    for line in text.splitlines():
        top = line and not line[0].isspace()
        if top:
            k = line.split(":", 1)[0].strip()
            skip = k in ("mixed-port", "port", "socks-port", "log-level", "external-controller",
                         "secret", "hosts", "dns")
            if k == "dns" and line.startswith("dns: {"):
                dns = json.loads(line[5:])
                dns["listen"] = f"127.0.0.1:{DNS_PORT}"
                out.append("dns: " + json.dumps(dns, ensure_ascii=False))
                continue
        if not skip:
            out.append(line)
    extra = [f"mixed-port: {MIXED}", "log-level: info", f"external-controller: 127.0.0.1:{CTRL}",
             f"secret: {SECRET}"]
    if panel_host:
        extra += ["hosts:", f"  {json.dumps(panel_host)}: 127.0.0.1"]
    run_cfg_text = "\n".join(extra + out) + "\n"
    if '"listen"' not in run_cfg_text:
        notes.append("profile had no single-line dns section; DNS listener not added")
    home = os.path.join(WORK, "home")
    os.makedirs(home, exist_ok=True)
    for f in ("GEOIP.metadb", "GEOSITE.dat"):
        src = os.path.join(ROOT, "assets", "data", f)
        if os.path.exists(src):
            shutil.copy(src, os.path.join(home, f))
    run_cfg = os.path.join(home, "config.yaml")
    open(run_cfg, "w", encoding="utf-8").write(run_cfg_text)
    shutil.copy(run_cfg, os.path.join(SHOTS, "core-profile.yaml.txt"))

    # 5. core: validate, then run
    for label, args in (("desktop", ["-c", run_cfg]), ("--android", ["-c", app_cfg, "--android"])):
        v = sh([CONCORD, "-t"] + args, check=False, cwd=home)
        warn = (v.stdout + v.stderr).strip()
        open(os.path.join(SHOTS, f"core-validate{label.replace('--', '-')}.txt"), "w").write(warn)
        try:
            ws = json.loads(v.stdout).get("warnings", [])
            summary = "; ".join(f"{w.get('code')} {w.get('path')}" for w in ws)[:300] or "no warnings"
        except Exception:  # noqa
            summary = re.sub(r"\s+", " ", warn)[:300]
        results.append(("core", f"concord -t {label} accepts the app profile ({CONCORD_KIND})",
                        v.returncode == 0, f"exit {v.returncode}; {summary}"))
    core_log_path = os.path.join(WORK, "concord.log")
    core = subprocess.Popen([CONCORD, "run", "-d", home, "-c", run_cfg],
                            stdout=open(core_log_path, "w"), stderr=subprocess.STDOUT)
    up = wait_port(CTRL, secs=40) and wait_port(MIXED, secs=10)
    results.append(("core", "core starts: mixed port + controller up", up and core.poll() is None,
                    f"mixed {MIXED}, controller {CTRL}"))
    if not up or core.poll() is not None:
        log(open(core_log_path).read()[-5000:])
        return finish(results, notes, t0, procs=[core, mock] + procs)
    try:
        _, prox = api("GET", "/proxies")
        loaded = set(prox.get("proxies", {}).keys())
    except Exception as e:  # noqa
        loaded = set()
        notes.append(f"/proxies failed: {e}")
    tun_ok = wait_port(TUNNEL, secs=5)
    results.append(("core", "private xb-tunnel listener open", tun_ok, f"127.0.0.1:{TUNNEL}"))

    # 6. per protocol
    proto_rows = []
    target = f"{ORIGIN_IP}:{HTTP_PORT}"
    for (label, inb, _n), node in zip(protos, nodes):
        name, tag = node["name"], inb["tag"]
        row = {"protocol": label, "node": name}
        row["loaded"] = name in loaded
        try:
            st, _ = api("PUT", f"/proxies/{q(group)}", {"name": name})
            row["select"] = st in (200, 204)
        except Exception as e:  # noqa
            row["select"] = False
            row["select_err"] = str(e)[:120]
        try:
            _, d = api("GET", f"/proxies/{q(name)}/delay?timeout=5000&url="
                       + q(f"http://{target}/generate_204"), timeout=12)
            row["delay"] = d.get("delay") if isinstance(d, dict) else None
        except Exception as e:  # noqa
            row["delay"] = None
            row["delay_err"] = str(e)[:120]
        before = sing.count(tag, target)
        rc, body, err = curl(["-x", f"http://127.0.0.1:{MIXED}", "-H", f"X-QA: {tag}",
                              f"http://{target}/ping"], timeout=15)
        time.sleep(0.3)
        via = sing.count(tag, target) > before
        row["http"] = rc == 0 and body.strip() == f"pong {tag}" and via
        row["http_detail"] = f"rc={rc} via-node={via}" + (f" {err[:80]}" if err else "")
        before_s = sing.count(tag, f"{ORIGIN_IP}:{HTTPS_PORT}")
        rc, body, err = curl(["-k", "-x", f"http://127.0.0.1:{MIXED}", "-H", f"X-QA: {tag}",
                              f"https://{ORIGIN_IP}:{HTTPS_PORT}/ping"], timeout=15)
        time.sleep(0.3)
        via_s = sing.count(tag, f"{ORIGIN_IP}:{HTTPS_PORT}") > before_s
        row["https"] = rc == 0 and body.strip() == f"pong {tag}" and via_s
        rc, out_s, err = curl(["-x", f"http://127.0.0.1:{MIXED}", "-o", "/dev/null", "-w",
                               "%{size_download} %{speed_download}", f"http://{target}/blob/{BLOB_MB}"],
                              timeout=120)
        try:
            size, speed = out_s.split()
            row["mbps"] = round(float(speed) / 1024 / 1024, 1)
            row["bulk"] = rc == 0 and int(float(size)) == BLOB_MB * 1024 * 1024
        except ValueError:
            row["mbps"], row["bulk"] = None, False
        row["bulk_detail"] = f"rc={rc}" + (f" {err[:80]}" if err else "")
        before_t = sing.count(tag, target)
        rc, body, err = curl(["-x", f"http://127.0.0.1:{TUNNEL}", "-H", f"X-QA: {tag}",
                              f"http://{target}/ping"], timeout=15)
        time.sleep(0.3)
        row["tunnel"] = rc == 0 and sing.count(tag, target) > before_t
        row["pass"] = all(row.get(k) for k in ("loaded", "select", "http", "https", "bulk", "tunnel")) \
            and row.get("delay")
        proto_rows.append(row)
        log("ROW", json.dumps(row, ensure_ascii=False))

    # 7. global checks (selected node = first one that passed, else first)
    good = next((r for r in proto_rows if r["pass"]), proto_rows[0])
    try:
        api("PUT", f"/proxies/{q(group)}", {"name": good["node"]})
    except Exception:  # noqa
        pass
    if panel_host:
        rc, body, err = curl(["-x", f"http://127.0.0.1:{MIXED}",
                              f"http://{panel_host}:{MOCK_PORT}/api/v1/guest/comm/config"], timeout=15)
        direct = rc == 0 and '"status"' in body and not sing.mentions(panel_host)
        results.append(("route", f"panel domain {panel_host} goes DIRECT (not via node)", direct,
                        f"rc={rc}, node log mentions host: {sing.mentions(panel_host)}"
                        + (f", {err[:80]}" if err else "")))
    try:
        rcode, ips = dns_query("www.google.com")
        fake = bool(ips) and all(ip.startswith("198.18.") for ip in ips)
        results.append(("dns", "DNS listener: foreign name -> fake-ip (198.18/16)", fake,
                        f"rcode={rcode} {ips}"))
    except Exception as e:  # noqa
        results.append(("dns", "DNS listener: foreign name -> fake-ip (198.18/16)", False, str(e)[:120]))
    try:
        rcode, ips = dns_query("localhost.ptlogin2.qq.com")
        real = bool(ips) and not any(ip.startswith("198.18.") for ip in ips)
        results.append(("dns", "DNS: fake-ip-filter name resolved for real via domestic DoH", real,
                        f"rcode={rcode} {ips}"))
    except Exception as e:  # noqa
        results.append(("dns", "DNS: fake-ip-filter name resolved for real via domestic DoH", False,
                        str(e)[:120]))
    before = sing.text().count("www.gstatic.com")
    rc, out_s, err = curl(["-x", f"http://127.0.0.1:{MIXED}", "-o", "/dev/null", "-w", "%{http_code}",
                           "http://www.gstatic.com/generate_204"], timeout=20)
    time.sleep(0.3)
    via = sing.text().count("www.gstatic.com") > before
    results.append(("route", "real foreign site by domain via node (www.gstatic.com 204)",
                    rc == 0 and out_s.strip() == "204" and via, f"rc={rc} code={out_s.strip()} via-node={via}"))
    return finish(results, notes, t0, proto_rows=proto_rows, procs=[core, mock] + procs)


def finish(results, notes, t0, proto_rows=(), procs=()):
    for p in procs:
        try:
            p.terminate()
            p.wait(timeout=5)
        except Exception:  # noqa
            p.kill()
    for f in ("concord.log", "sing-box.log", "xray.log", "xray-access.log", "mock.log", "core-test.log",
              "sing-box.json"):
        src = os.path.join(WORK, f)
        if os.path.exists(src):
            data = open(src, encoding="utf-8", errors="replace").read()
            data = data.replace(SECRET, "<secret>")
            open(os.path.join(SHOTS, "core-" + f.replace(".log", "") + ".txt"), "w").write(data[-400000:])
    # Known upstream issue, not our code (checked locally 2026-12-31): the
    # Concord client's REALITY handshake is rejected by Xray >= 26.9.x servers
    # ("authentication failed"); Xray 25.8.3 / 26.3.27 and sing-box accept it.
    # Reported in its own row, doesn't fail OVERALL.
    def known(r):
        return (not r["pass"]) and "Xray server" in r["protocol"]
    ok_all = all(r[2] for r in results) and proto_rows and \
        all(r["pass"] or known(r) for r in proto_rows)
    y = lambda b: "PASS" if b else "FAIL"  # noqa
    md = ["## core connection test", "",
          f"core: {CONCORD_KIND}; servers: sing-box {os.environ.get('SINGBOX_VERSION', '?')}, "
          f"xray {os.environ.get('XRAY_VERSION', '-')}; "
          f"origin {ORIGIN_IP}; bulk {BLOB_MB} MB; {int(time.time() - t0)} s", ""]
    if proto_rows:
        md += ["| protocol | loaded | url-test ms | HTTP via node | HTTPS via node | bulk MB/s | tunnel port | result |",
               "|---|---|---|---|---|---|---|---|"]
        for r in proto_rows:
            md.append(f"| {r['protocol']} | {y(r['loaded'])} | {r.get('delay') or 'FAIL'} | "
                      f"{y(r['http'])} | {y(r['https'])} | {r.get('mbps') if r.get('bulk') else 'FAIL'} | "
                      f"{y(r['tunnel'])} | **{'KNOWN ISSUE' if known(r) else y(r['pass'])}** |")
        md.append("")
        if any(known(r) for r in proto_rows):
            md.append("- KNOWN ISSUE: Concord client REALITY vs Xray server >= 26.9.x (REALITY library update in "
                      "Xray 26.9.8) is rejected with 'authentication failed'. Same client works with sing-box "
                      "servers and with Xray 25.8.3 / 26.3.27. Use a sing-box based node backend (or Xray <= 26.3.27) "
                      "for REALITY until Concord / Xray fix it.")
        for r in proto_rows:
            if not r["pass"]:
                md.append(f"- {r['protocol']}: " + json.dumps(
                    {k: v for k, v in r.items() if k not in ("protocol",)}, ensure_ascii=False))
        md.append("")
    md += ["| area | check | result | detail |", "|---|---|---|---|"]
    for area, check, ok, detail in results:
        md.append(f"| {area} | {check} | {y(ok)} | {str(detail).replace('|', '/')} |")
    for n in notes:
        md.append(f"- note: {n}")
    md.append("")
    md.append(f"OVERALL: {y(ok_all)}")
    open(os.path.join(SHOTS, "qa-core.md"), "w").write("\n".join(md) + "\n")
    log("\n".join(md))
    return 0 if ok_all else 1


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as e:  # noqa
        import traceback
        log(traceback.format_exc())
        open(os.path.join(SHOTS, "qa-core.md"), "w").write(
            "## core connection test\n\nFAIL: harness error: " + str(e) + "\n\n```\n"
            + traceback.format_exc()[-3000:] + "\n```\n")
        for f in ("concord.log", "sing-box.log", "mock.log"):
            src = os.path.join(WORK, f)
            if os.path.exists(src):
                shutil.copy(src, os.path.join(SHOTS, "core-" + f.replace(".log", "") + ".txt"))
        sys.exit(1)
