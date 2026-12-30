#!/usr/bin/env python3
"""xbconfig.py —— 生成 / 签名 / 校验「引导配置」(boot config)。只用 Python 标准库。

用法：
  python3 xbconfig.py keygen  --out boot_private.key          # 生成密钥对（只做一次）
  python3 xbconfig.py sign    --key boot_private.key --in boot.json --out dist/
  python3 xbconfig.py verify  --pub <公钥base64> --file dist/boot.txt

  python3 xbconfig.py sites-keygen --out sites_private.key   # 「发现」页站点文档的签名密钥（第 5 轮）
        # 打印两行：SITES_SIGNING_KEY（填 Cloudflare Worker 机密）和 SITES_PUBKEY（填 GitHub Secrets）
  python3 xbconfig.py sites-verify --pub <SITES_PUBKEY> --file sites.txt   # 或 --url https://sites.example.com/sites.json
  python3 xbconfig.py sites-sign   --key sites_private.key --in sites.json --out sites.txt  # 不用 Worker、手工签（可选）

  python3 xbconfig.py nodes-export --panel https://面板域名 --admin-path 后台路径 --out nodes-import.json
        # 第 6 轮「带锁节点」：在你自己电脑上读 Xboard 管理接口，生成「只有名称 / 标签 / 倍率 / 权限组」的
        # 节点文件（不含地址 / 端口 / 密码），再到 sites-admin 后台「节点」页导入。
        # 管理员令牌从环境变量 XBOARD_ADMIN_TOKEN 读（不会写进文件 / 命令历史）。
  python3 xbconfig.py nodes-verify --pub <SITES_PUBKEY> --url https://sites.example.com/nodes.json

  python3 xbconfig.py filehash app-arm64-v8a.apk GEOSITE.dat    # 算 sha256 + 大小，打印可粘贴的 JSON
  python3 xbconfig.py geo --out geo/ --base https://dl1.example.com/geo/ [--base https://镜像2/geo/]
        # 从 MetaCubeX/meta-rules-dat 下载最新 geoip.metadb / geosite.dat（/ GeoLite2-ASN.mmdb），
        # 算哈希，生成 geo/geo.json（"geo" 字段）。把 geo/ 里的文件上传到每个 --base 镜像，
        # 再把 geo.json 的内容合并进 boot.json，重新 sign。

boot.json 里可选的第 6 轮字段：
  "nodes_url": ["https://sites.example.com/nodes.json"]   # 节点目录地址（也可写成一个字符串）

boot.json 里可选的第 5 轮字段：
  "sites_url": ["https://sites.example.com/sites.json", "https://cfg.example.net/sites.txt"]   # 站点文档地址（也可写成一个字符串）

boot.json 里可选的第 4 轮字段（sign 时会检查格式）：
  "geo":    {"version": "20261230", "files": {"geosite": {"urls": [...], "sha256": "<64位hex>", "size": 123}, "mmdb": {...}}}
  "update": {..., "apk": {"arm64-v8a": {"urls": [...], "sha256": "...", "size": 123},
                         "armeabi-v7a": {...}, "x86_64": {...}, "universal": {...}}}

sign 会生成：
  dist/boot.txt        整份签名内容（XBC1.xxx.yyy），上传到各个静态地址
  dist/txt_records.txt 每行一条 DNS TXT 记录（已分片，每条 <=240 字符）
  dist/boot.json       实际签进去的 JSON（自动补了 v / ver / iat / exp）

私钥 boot_private.key 只放在你自己的电脑或探测服务器上，千万不要提交到 GitHub。
App 里只放公钥（GitHub Secrets 的 CONFIG_PUBKEY）。
"""
import argparse
import base64
import hashlib
import json
import os
import sys
import time

# ---------------------------------------------------------------- Ed25519
# RFC 8032 reference arithmetic (pure Python, fine for a few signatures).
_p = 2**255 - 19
_q = 2**252 + 27742317777372353535851937790883648493
_d = (-121665 * pow(121666, _p - 2, _p)) % _p
_sqrtm1 = pow(2, (_p - 1) // 4, _p)


def _recover_x(y, sign):
    if y >= _p:
        return None
    x2 = (y * y - 1) * pow(_d * y * y + 1, _p - 2, _p)
    if x2 % _p == 0:
        return None if sign else 0
    x = pow(x2, (_p + 3) // 8, _p)
    if (x * x - x2) % _p != 0:
        x = x * _sqrtm1 % _p
    if (x * x - x2) % _p != 0:
        return None
    if (x & 1) != sign:
        x = _p - x
    return x


_gy = 4 * pow(5, _p - 2, _p) % _p
_gx = _recover_x(_gy, 0)
_G = (_gx, _gy, 1, _gx * _gy % _p)


def _add(P, Q):
    A = (P[1] - P[0]) * (Q[1] - Q[0]) % _p
    B = (P[1] + P[0]) * (Q[1] + Q[0]) % _p
    C = 2 * P[3] * Q[3] * _d % _p
    D = 2 * P[2] * Q[2] % _p
    E, F, G, H = B - A, D - C, D + C, B + A
    return (E * F % _p, G * H % _p, F * G % _p, E * H % _p)


def _mul(s, P):
    Q = (0, 1, 1, 0)
    while s > 0:
        if s & 1:
            Q = _add(Q, P)
        P = _add(P, P)
        s >>= 1
    return Q


def _compress(P):
    zinv = pow(P[2], _p - 2, _p)
    x = P[0] * zinv % _p
    y = P[1] * zinv % _p
    return int.to_bytes(y | ((x & 1) << 255), 32, "little")


def _decompress(b):
    if len(b) != 32:
        return None
    y = int.from_bytes(b, "little")
    sign = y >> 255
    y &= (1 << 255) - 1
    x = _recover_x(y, sign)
    if x is None:
        return None
    return (x, y, 1, x * y % _p)


def _sha512_int(*parts):
    return int.from_bytes(hashlib.sha512(b"".join(parts)).digest(), "little")


def _expand(seed):
    h = hashlib.sha512(seed).digest()
    a = int.from_bytes(h[:32], "little")
    a &= (1 << 254) - 8
    a |= 1 << 254
    return a, h[32:]


def public_key(seed):
    a, _ = _expand(seed)
    return _compress(_mul(a, _G))


def sign(seed, msg):
    a, prefix = _expand(seed)
    A = _compress(_mul(a, _G))
    r = _sha512_int(prefix, msg) % _q
    R = _compress(_mul(r, _G))
    h = _sha512_int(R, A, msg) % _q
    s = (r + h * a) % _q
    return R + int.to_bytes(s, 32, "little")


def verify(pub, msg, sig):
    if len(sig) != 64:
        return False
    A = _decompress(pub)
    R = _decompress(sig[:32])
    if A is None or R is None:
        return False
    s = int.from_bytes(sig[32:], "little")
    if s >= _q:
        return False
    h = _sha512_int(sig[:32], pub, msg) % _q
    sB = _mul(s, _G)
    hA = _mul(h, A)
    RhA = _add(R, hA)
    return _compress(sB) == _compress(RhA)


# ------------------------------------------------------------ envelope
PREFIX = "XBC1"
CHUNK = 240


def b64u(b):
    return base64.urlsafe_b64encode(b).rstrip(b"=").decode()


def b64u_dec(s):
    return base64.urlsafe_b64decode(s + "=" * (-len(s) % 4))


def load_seed(path):
    raw = open(path, "r", encoding="utf-8").read().strip()
    seed = base64.b64decode(raw)
    if len(seed) != 32:
        sys.exit("私钥文件格式不对（应为 32 字节 base64）")
    return seed


def make_envelope(seed, cfg, valid_days=180, ver=None):
    now = int(time.time())
    cfg = dict(cfg)
    cfg["v"] = 1
    cfg["ver"] = int(ver if ver is not None else max(now, int(cfg.get("ver", 0)) + 1))
    cfg["iat"] = now
    cfg["exp"] = now + int(valid_days) * 86400
    payload = b64u(json.dumps(cfg, ensure_ascii=False, separators=(",", ":")).encode())
    signed = f"{PREFIX}.{payload}"
    sig = sign(seed, signed.encode("ascii"))
    return f"{signed}.{b64u(sig)}", cfg


def txt_records(envelope):
    if len(envelope) <= CHUNK:
        return [envelope]
    parts = [envelope[i : i + CHUNK] for i in range(0, len(envelope), CHUNK)]
    n = len(parts)
    return [f"{PREFIX}:{i + 1}/{n}:{c}" for i, c in enumerate(parts)]


def verify_envelope(envelope, pub_b64, prefix=PREFIX):
    """Verify "<prefix>.<b64url(json)>.<b64url(sig)>". The prefix is part of the signed bytes, so a
    sites document (XBS1) can never be replayed as a boot config (XBC1) or the other way round; the
    payload "kind" is checked as well (boot: absent or "boot"; sites: "sites")."""
    parts = envelope.strip().split(".")
    if len(parts) != 3 or parts[0] != prefix:
        return None
    try:
        ok = verify(base64.b64decode(pub_b64), f"{prefix}.{parts[1]}".encode(), b64u_dec(parts[2]))
        cfg = json.loads(b64u_dec(parts[1])) if ok else None
    except (ValueError, TypeError):
        return None
    if not isinstance(cfg, dict):
        return None
    kind = cfg.get("kind")
    if prefix == PREFIX and kind not in (None, "boot"):
        return None
    if prefix == SITES_PREFIX and kind != "sites":
        return None
    if prefix == NODES_PREFIX and kind != "nodes":
        return None
    return cfg


# ------------------------------------------------------- sites (round 5)
SITES_PREFIX = "XBS1"
SITES_VALID_DAYS = 30


def make_sites_envelope(seed, doc, version=None, valid_days=SITES_VALID_DAYS, issued_at=None):
    """Sign a 「发现」页 sites document exactly like cloudflare-worker/sites-admin.js does."""
    now = int(issued_at if issued_at is not None else time.time())
    payload = {
        "v": 1,
        "kind": "sites",
        "version": int(version if version is not None else max(now, int(doc.get("version", 0)) + 1)),
        "issued_at": now,
        "expires_at": now + int(valid_days) * 86400,
        "groups": doc.get("groups", []),
        "sites": doc.get("sites", []),
        "banners": doc.get("banners", []),
    }
    body = b64u(json.dumps(payload, ensure_ascii=False, separators=(",", ":")).encode())
    signed = f"{SITES_PREFIX}.{body}"
    return f"{signed}.{b64u(sign(seed, signed.encode('ascii')))}", payload


# ------------------------------------------------------- nodes (round 6)
NODES_PREFIX = "XBN1"


def _to_int(v):
    if isinstance(v, bool):
        return None
    if isinstance(v, int):
        return v
    if isinstance(v, str) and v.strip().lstrip("-").isdigit():
        return int(v.strip())
    return None


def _tag_list(v):
    if isinstance(v, str):
        try:
            v = json.loads(v)
        except ValueError:
            v = v.replace("，", ",").split(",")
    out = []
    for t in v if isinstance(v, list) else []:
        x = str(t if t is not None else "").strip()[:12]
        if x and x not in out:
            out.append(x)
        if len(out) >= 6:
            break
    return out


def sanitize_xboard_server(row):
    """Xboard admin getNodes row -> catalog entry. Same WHITELIST as sites-admin.js
    sanitizeXboardServer: host / port / password / protocol_settings ... are never copied.
    Nodes with show = false (not given to users by Xboard either) are skipped."""
    if not isinstance(row, dict):
        return None
    rid = row.get("id")
    sid = _to_int(rid[1:] if isinstance(rid, str) and rid[:1] == "x" else rid)
    name = str(row.get("name") or "").strip()[:60]
    if sid is None or not name:
        return None
    if "show" in row and row["show"] not in (True, 1, "1", "true"):
        return None
    try:
        rate = float(row.get("rate"))
        rate = round(rate, 2) if 0 < rate < 100 else None
    except (TypeError, ValueError):
        rate = None
    groups = []
    for g in row.get("group_ids", row.get("groups")) or []:
        n = _to_int(g)
        if n is not None and n >= 0 and n not in groups:
            groups.append(n)
    return {"id": f"x{sid}", "src": "xboard", "name": name, "tags": _tag_list(row.get("tags")),
            "rate": rate, "groups": groups[:50], "sort": _to_int(row.get("sort")) or 0}


def make_nodes_envelope(seed, nodes, groups=(), version=None, valid_days=SITES_VALID_DAYS, issued_at=None):
    """Sign a node catalog exactly like sites-admin.js (buildNodesPayload + XBN1)."""
    now = int(issued_at if issued_at is not None else time.time())
    payload = {
        "v": 1,
        "kind": "nodes",
        "version": int(version if version is not None else now),
        "issued_at": now,
        "expires_at": now + int(valid_days) * 86400,
        "groups": list(groups),
        "nodes": list(nodes),
    }
    body = b64u(json.dumps(payload, ensure_ascii=False, separators=(",", ":")).encode())
    signed = f"{NODES_PREFIX}.{body}"
    return f"{signed}.{b64u(sign(seed, signed.encode('ascii')))}", payload


# ----------------------------------------------------------- validation
GEO_KEYS = {"mmdb": "GEOIP.metadb", "geosite": "GEOSITE.dat", "asn": "ASN.mmdb"}
APK_KEYS = {"arm64-v8a", "armeabi-v7a", "x86_64", "x86", "universal"}
GEO_SOURCES = {
    "mmdb": "https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest/geoip.metadb",
    "geosite": "https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest/geosite.dat",
    "asn": "https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest/GeoLite2-ASN.mmdb",
}


def _check_file_entry(where, e, errors):
    if not isinstance(e, dict):
        errors.append(f"{where}: 应该是对象")
        return
    urls = e.get("urls") or ([e["url"]] if e.get("url") else [])
    if not urls or not all(isinstance(u, str) and u.startswith("https://") for u in urls):
        errors.append(f"{where}.urls: 至少一个、且必须全是 https:// 地址")
    h = str(e.get("sha256", ""))
    if len(h) != 64 or any(c not in "0123456789abcdef" for c in h.lower()):
        errors.append(f"{where}.sha256: 必须是 64 位十六进制")
    elif set(h) == {"0"}:
        errors.append(f"{where}.sha256: 还是示例里的占位值，请用 filehash 算出真实值")
    if "size" in e and (not isinstance(e["size"], int) or e["size"] < 0):
        errors.append(f"{where}.size: 必须是非负整数（字节）")


def validate_cfg(cfg):
    """Return a list of problems in the optional round-4/5 fields (empty = OK)."""
    errors = []
    if "kind" in cfg and cfg["kind"] != "boot":
        errors.append('kind: 引导配置里不能写 kind（或只能是 "boot"）')
    for key in ("sites_url", "sites_urls", "nodes_url", "nodes_urls"):
        if key in cfg:
            v = cfg[key]
            vs = [v] if isinstance(v, str) else v
            if not isinstance(vs, list) or not vs or not all(isinstance(u, str) and u.startswith("https://") for u in vs):
                errors.append(f"{key}: 必须是 https:// 地址（一个字符串或列表）")
    geo = cfg.get("geo")
    if geo is not None:
        files = geo.get("files") if isinstance(geo, dict) else None
        if not isinstance(files, dict) or not files:
            errors.append("geo.files: 缺少或为空")
        else:
            for k, e in files.items():
                if k not in GEO_KEYS:
                    errors.append(f"geo.files.{k}: 只支持 {', '.join(GEO_KEYS)}")
                else:
                    _check_file_entry(f"geo.files.{k}", e, errors)
    apk = (cfg.get("update") or {}).get("apk")
    if apk is not None:
        if not isinstance(apk, dict):
            errors.append("update.apk: 应该是对象")
        else:
            for k, e in apk.items():
                if k not in APK_KEYS:
                    errors.append(f"update.apk.{k}: 只支持 {', '.join(sorted(APK_KEYS))}")
                else:
                    _check_file_entry(f"update.apk.{k}", e, errors)
    return errors


def file_sha256(path):
    h = hashlib.sha256()
    size = 0
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
            size += len(chunk)
    return h.hexdigest(), size


# ----------------------------------------------------------------- CLI
def cmd_keygen(a):
    if os.path.exists(a.out):
        sys.exit(f"{a.out} 已存在，不会覆盖（换密钥会让旧版 App 不认新配置）")
    seed = os.urandom(32)
    fd = os.open(a.out, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(fd, "w") as f:
        f.write(base64.b64encode(seed).decode() + "\n")
    print("私钥已保存：", a.out, "（权限 600，不要上传、不要提交到 GitHub）")
    print("公钥（填到 GitHub Secrets 的 CONFIG_PUBKEY）：")
    print(base64.b64encode(public_key(seed)).decode())


def cmd_sign(a):
    seed = load_seed(a.key)
    cfg = json.load(open(a.inp, encoding="utf-8"))
    problems = validate_cfg(cfg)
    if problems:
        sys.exit("boot.json 格式有问题，没有签名：\n  " + "\n  ".join(problems))
    env, full = make_envelope(seed, cfg, a.days)
    os.makedirs(a.out, exist_ok=True)
    open(os.path.join(a.out, "boot.txt"), "w").write(env + "\n")
    recs = txt_records(env)
    open(os.path.join(a.out, "txt_records.txt"), "w").write("\n".join(recs) + "\n")
    json.dump(full, open(os.path.join(a.out, "boot.json"), "w"), ensure_ascii=False, indent=2)
    print(f"已签名：ver={full['ver']}  有效期至 {time.strftime('%Y-%m-%d', time.localtime(full['exp']))}")
    print(f"整份长度 {len(env)} 字符，TXT 记录 {len(recs)} 条 -> {a.out}/txt_records.txt")
    print("公钥：", base64.b64encode(public_key(seed)).decode())


def cmd_verify(a):
    env = open(a.file).read().strip()
    cfg = verify_envelope(env, a.pub)
    if cfg is None:
        sys.exit("签名校验失败")
    print("签名正确：", json.dumps(cfg, ensure_ascii=False, indent=2))


def cmd_sites_keygen(a):
    if os.path.exists(a.out):
        sys.exit(f"{a.out} 已存在，不会覆盖（换密钥后旧版 App 不认新文档，除非把新旧公钥都放进 SITES_PUBKEY）")
    seed = os.urandom(32)
    fd = os.open(a.out, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(fd, "w") as f:
        f.write(base64.b64encode(seed).decode() + "\n")
    print("私钥已保存：", a.out, "（权限 600，不要上传、不要提交到 GitHub）")
    print()
    print("① Cloudflare → sites-admin Worker → 设置 → 变量和机密 → 添加「机密」")
    print("   名称：SITES_SIGNING_KEY")
    print("   值：  " + base64.b64encode(seed).decode())
    print()
    print("② GitHub 仓库 → Settings → Secrets and variables → Actions → New repository secret")
    print("   名称：SITES_PUBKEY")
    print("   值：  " + base64.b64encode(public_key(seed)).decode())
    print()
    print("这把密钥只用来签「发现」页站点列表，和引导配置的 boot_private.key 分开保管。")


def _read_text(a):
    if getattr(a, "url", None):
        import urllib.request

        if not a.url.startswith("https://") and not a.url.startswith("http://127.0.0.1"):
            sys.exit("--url 必须是 https://")
        req = urllib.request.Request(a.url, headers={"User-Agent": "xbconfig"})
        with urllib.request.urlopen(req, timeout=20) as r:
            return r.read(1 << 20).decode("utf-8", "replace").strip()
    return open(a.file, encoding="utf-8").read().strip()


def cmd_sites_verify(a):
    doc = verify_envelope(_read_text(a), a.pub, SITES_PREFIX)
    if doc is None:
        sys.exit("签名校验失败（公钥不对、内容被改过，或者这不是站点文档）")
    left = doc.get("expires_at", 0) - int(time.time())
    print(f"签名正确：version={doc.get('version')}  站点 {len(doc.get('sites', []))} 个  "
          f"轮播 {len(doc.get('banners', []))} 个  " + (f"{left // 86400} 天后过期" if left > 0 else "⚠️ 已过期"))
    if a.verbose:
        print(json.dumps(doc, ensure_ascii=False, indent=2))


def cmd_sites_sign(a):
    seed = load_seed(a.key)
    doc = json.load(open(a.inp, encoding="utf-8"))
    for i, s in enumerate(doc.get("sites", [])):
        if not str(s.get("url", "")).startswith("https://"):
            sys.exit(f"第 {i + 1} 个站点的网址必须是 https://")
    env, payload = make_sites_envelope(seed, doc, a.version, a.days)
    open(a.out, "w").write(env + "\n")
    print(f"已签名：version={payload['version']} -> {a.out}")
    print("公钥：", base64.b64encode(public_key(seed)).decode())


def _xboard_get(panel, admin_path, token, path, opener=None):
    import urllib.request
    import urllib.error
    url = f"{panel.rstrip('/')}/api/v2/{admin_path.strip('/')}{path}"
    auth = token if token.lower().startswith("bearer ") else "Bearer " + token
    req = urllib.request.Request(url, headers={"Authorization": auth, "Accept": "application/json",
                                               "User-Agent": "xbconfig-nodes-export"})
    try:
        with (opener or urllib.request.urlopen)(req, timeout=20) as r:
            j = json.loads(r.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        if e.code in (401, 403):
            sys.exit("Xboard 拒绝访问：管理员令牌无效或已过期")
        sys.exit(f"Xboard 返回 HTTP {e.code}：{url}（检查面板地址 / 后台路径）")
    except (urllib.error.URLError, ValueError) as e:
        sys.exit(f"连不上 Xboard 或返回的不是 JSON：{e}")
    data = j.get("data") if isinstance(j, dict) else j
    if not isinstance(data, list):
        sys.exit("Xboard 返回的不是列表")
    return data


def cmd_nodes_export(a):
    token = os.environ.get("XBOARD_ADMIN_TOKEN", "").strip()
    if not token:
        sys.exit("请先设置环境变量 XBOARD_ADMIN_TOKEN（管理员登录令牌，见 docs/round6/带锁节点.md）")
    if not a.panel.startswith("https://") and not a.allow_http:
        sys.exit("--panel 必须是 https:// 地址")
    servers = _xboard_get(a.panel, a.admin_path, token, "/server/manage/getNodes")
    try:
        groups = _xboard_get(a.panel, a.admin_path, token, "/server/group/fetch")
    except SystemExit:
        groups = []
    # Xboard-shaped but whitelisted (same field names as getNodes, minus everything sensitive),
    # so the sites-admin import treats it exactly like a live sync.
    clean = [{"id": int(x["id"][1:]), "name": x["name"], "tags": x["tags"], "rate": x["rate"],
              "group_ids": x["groups"], "sort": x["sort"], "show": True}
             for x in (sanitize_xboard_server(r) for r in servers) if x]
    gs = []
    for g in groups:
        gid = _to_int(g.get("id")) if isinstance(g, dict) else None
        name = str(g.get("name") or "").strip()[:20] if isinstance(g, dict) else ""
        if gid is not None and name:
            gs.append({"id": gid, "name": name})
    if not clean:
        sys.exit("Xboard 没有返回任何可显示的节点（show 打开的节点）")
    out = {"kind": "nodes-import", "exported_at": int(time.time()), "groups": gs, "servers": clean}
    text = json.dumps(out, ensure_ascii=False, indent=2)
    for bad in ('"host"', '"port"', '"password"', '"protocol_settings"', '"server_port"'):
        assert bad not in text, bad  # whitelist guarantee
    open(a.out, "w", encoding="utf-8").write(text + "\n")
    no_group = [n["name"] for n in clean if not n["group_ids"]]
    print(f"已导出 {len(clean)} 个节点、{len(gs)} 个权限组 -> {a.out}（不含地址 / 端口 / 密码）")
    if no_group:
        print("⚠️ 这些节点没有权限组，任何套餐都解锁不了：" + "、".join(no_group[:10]))
    print("下一步：sites-admin 后台 → 节点 → 导入节点文件")


def cmd_nodes_verify(a):
    doc = verify_envelope(_read_text(a), a.pub, NODES_PREFIX)
    if doc is None:
        sys.exit("签名校验失败（公钥不对、内容被改过，或者这不是节点目录）")
    left = doc.get("expires_at", 0) - int(time.time())
    nodes = doc.get("nodes", [])
    leaked = [n.get("name") for n in nodes if any(k in n for k in ("host", "port", "password", "uuid"))]
    print(f"签名正确：version={doc.get('version')}  节点 {len(nodes)} 个  权限组 {len(doc.get('groups', []))} 个  "
          + (f"{left // 86400} 天后过期" if left > 0 else "⚠️ 已过期"))
    if leaked:
        sys.exit("⚠️ 目录里出现了地址 / 端口字段：" + "、".join(map(str, leaked)))
    if a.verbose:
        print(json.dumps(doc, ensure_ascii=False, indent=2))


def cmd_filehash(a):
    out = {}
    for p in a.files:
        h, size = file_sha256(p)
        out[os.path.basename(p)] = {"sha256": h, "size": size}
        print(f"{h}  {size:>10}  {p}")
    print(json.dumps(out, ensure_ascii=False, indent=2))


def cmd_geo(a):
    import urllib.request

    os.makedirs(a.out, exist_ok=True)
    bases = [b if b.endswith("/") else b + "/" for b in a.base]
    if not bases or not all(b.startswith("https://") for b in bases):
        sys.exit("--base 至少一个，且必须是 https://")
    keys = ["mmdb", "geosite"] + (["asn"] if a.asn else [])
    files = {}
    for k in keys:
        name = GEO_KEYS[k]
        path = os.path.join(a.out, name)
        if not a.no_download:
            print("下载", GEO_SOURCES[k])
            req = urllib.request.Request(GEO_SOURCES[k], headers={"User-Agent": "xbconfig"})
            with urllib.request.urlopen(req, timeout=120) as r, open(path + ".part", "wb") as f:
                while True:
                    chunk = r.read(1 << 20)
                    if not chunk:
                        break
                    f.write(chunk)
            os.replace(path + ".part", path)
        if not os.path.exists(path):
            sys.exit(f"缺少文件 {path}")
        h, size = file_sha256(path)
        files[k] = {"urls": [b + name for b in bases], "sha256": h, "size": size}
    geo = {"version": time.strftime("%Y%m%d"), "files": files}
    open(os.path.join(a.out, "geo.json"), "w", encoding="utf-8").write(
        json.dumps({"geo": geo}, ensure_ascii=False, indent=2) + "\n")
    print(f"已生成 {a.out}/geo.json；把 {', '.join(GEO_KEYS[k] for k in keys)} 上传到：")
    for b in bases:
        print("  ", b)
    print("再把 geo.json 里的 \"geo\" 合并进 boot.json，重新 sign。")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sp = ap.add_subparsers(dest="cmd", required=True)
    k = sp.add_parser("keygen")
    k.add_argument("--out", default="boot_private.key")
    s = sp.add_parser("sign")
    s.add_argument("--key", required=True)
    s.add_argument("--in", dest="inp", required=True)
    s.add_argument("--out", default="dist")
    s.add_argument("--days", type=int, default=180)
    v = sp.add_parser("verify")
    v.add_argument("--pub", required=True)
    v.add_argument("--file", required=True)
    fh = sp.add_parser("filehash")
    fh.add_argument("files", nargs="+")
    g = sp.add_parser("geo")
    g.add_argument("--out", default="geo")
    g.add_argument("--base", action="append", default=[], help="镜像目录地址，可写多次")
    g.add_argument("--asn", action="store_true", help="同时生成 ASN.mmdb（规则里用到 IP-ASN 才需要）")
    g.add_argument("--no-download", action="store_true", help="不下载，直接用 --out 里已有的文件")
    sk = sp.add_parser("sites-keygen")
    sk.add_argument("--out", default="sites_private.key")
    sv = sp.add_parser("sites-verify")
    sv.add_argument("--pub", required=True)
    sv.add_argument("--file")
    sv.add_argument("--url")
    sv.add_argument("-v", "--verbose", action="store_true")
    ss = sp.add_parser("sites-sign")
    ss.add_argument("--key", required=True)
    ss.add_argument("--in", dest="inp", required=True)
    ss.add_argument("--out", default="sites.txt")
    ss.add_argument("--version", type=int, default=None)
    ss.add_argument("--days", type=int, default=SITES_VALID_DAYS)
    ne = sp.add_parser("nodes-export")
    ne.add_argument("--panel", required=True, help="https://面板域名（不带路径）")
    ne.add_argument("--admin-path", required=True, help="Xboard 后台路径（系统设置 → 安全）")
    ne.add_argument("--out", default="nodes-import.json")
    ne.add_argument("--allow-http", action="store_true", help=argparse.SUPPRESS)
    nv = sp.add_parser("nodes-verify")
    nv.add_argument("--pub", required=True)
    nv.add_argument("--file")
    nv.add_argument("--url")
    nv.add_argument("-v", "--verbose", action="store_true")
    a = ap.parse_args()
    if a.cmd in ("sites-verify", "nodes-verify") and not (a.file or a.url):
        sys.exit(f"{a.cmd} 需要 --file 或 --url")
    {"sites-keygen": cmd_sites_keygen, "sites-verify": cmd_sites_verify, "sites-sign": cmd_sites_sign,
     "nodes-export": cmd_nodes_export, "nodes-verify": cmd_nodes_verify,
     "keygen": cmd_keygen, "sign": cmd_sign, "verify": cmd_verify,
     "filehash": cmd_filehash, "geo": cmd_geo}[a.cmd](a)


if __name__ == "__main__":
    main()
