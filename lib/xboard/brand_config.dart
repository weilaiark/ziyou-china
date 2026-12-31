// =====================================================================
//  品牌配置 —— 打包前只需要改这个文件
//  Brand config: the ONLY file you normally need to edit before building.
// =====================================================================
import 'package:flutter/widgets.dart';

class BrandConfig {
  BrandConfig._();

  /// App 显示名称（窗口标题、登录页、关于页）
  static const String appName = '自由加速';

  /// 一句话简介，显示在登录页 Logo 下方
  static const String slogan = '稳定 · 高速 · 全平台';

  /// Xboard 面板地址（只写域名，不要带 /api/v1，结尾不要带 /）。
  /// 可以写多个：第一个连不上会自动按顺序尝试下一个（防止主域名被墙）。
  /// 必须是 https://，http:// 地址会被拒绝。
  static const List<String> apiBaseUrls = [
    'https://api.example.com',
    // 'https://backup.example.net',
  ];

  /// 主题色（品牌色），ARGB 格式：0xFF + 六位颜色
  static const Color primaryColor = Color(0xFF3B82F6);

  /// 登录页 / 关于页 Logo（放到 assets/xboard/ 下，并在 pubspec.yaml 的 assets 里登记）
  static const String logoAsset = 'assets/xboard/logo.png';

  /// 客服 / Telegram 群链接（「我的」页面「联系客服」按钮）。留空则隐藏。
  static const String supportUrl = 'https://t.me/your_group';

  /// （旧，第 10 轮）外部发卡网地址。第 11 轮起礼品卡直接在 App 里卖
  /// （见 [giftShopEnabled]），这个留空即可；只有在 App 内商店没开时，填了才会在
  /// 「兑换礼品卡」页显示一个跳到网页的「去购买礼品卡」按钮。
  static const String giftCardShopUrl = '';

  /// 更多客服渠道（国内用户常用）。留空的不显示。
  /// QQ 群：填 QQ 群号（App 里点一下复制群号），或填加群链接（https://qm.qq.com/...）
  static const String supportQQ = '';

  /// 微信客服：填微信号（App 里点一下复制），或填企业微信客服链接（https://work.weixin.qq.com/kfid/...）
  static const String supportWeChat = '';

  /// 邮箱客服，留空不显示
  static const String supportEmail = '';

  /// 官网或下载页（「检查更新」的兜底地址；引导配置里的 update.urls 优先）。
  static const String updateUrl = 'https://example.com/download';

  /// 邀请链接模板，{code} 会被替换成邀请码。
  /// Xboard 默认前端的注册页是 /#/register?code=xxx
  static const String inviteLinkTemplate =
      'https://panel.example.com/#/register?code={code}';

  /// 客户端版本号（展示用，真实版本号在 pubspec.yaml 的 version）
  static const String version = '1.0.0';

  /// 货币符号（Xboard 后台「站点 → 货币符号」保持一致）
  static const String currencySymbol = '¥';

  /// 订阅自动刷新间隔
  static const Duration subscribeRefreshInterval = Duration(minutes: 30);

  /// 自动选择最快节点时使用的测速地址
  static const String delayTestUrl = 'https://www.gstatic.com/generate_204';

  // ------------------------------------------------------------------
  //  安全设置（详见 安全与反爬设计.md）
  // ------------------------------------------------------------------

  /// 调试版开关：只有打包时加 `--dart-define=XBOARD_DEBUG=true` 才为 true。
  /// 正式版保持 false。
  static const bool debugBuild = bool.fromEnvironment('XBOARD_DEBUG');

  /// 是否允许「我的 → 连续点版本号 7 次」打开 FlClash 原版高级界面。
  /// 原版界面里能看到配置文件、连接记录和日志，会暴露节点 IP，
  /// 所以只在调试版开放，正式版一律关闭。
  static const bool allowAdvancedMode = debugBuild;

  /// 请求签名密钥：App 每次访问面板接口和拉订阅，都会用它算一个带时间戳的
  /// 签名（X-Client-Ts / X-Client-Nonce / X-Client-Sign），面板前面的
  /// Cloudflare Worker（cloudflare-worker/api-guard.js）验签，没签名或签名
  /// 不对的请求（浏览器、爬虫、抓包重放）一律返回 404。
  /// 不要直接写在这里！源码是公开的（GPL-3.0）。
  /// 在 GitHub 仓库 Secrets 里添加 CLIENT_KEY，打包时自动注入。
  static const String clientKey = String.fromEnvironment('CLIENT_KEY');

  // ------------------------------------------------------------------
  //  防封锁：订阅域名、签名引导配置、优选 IP、引导节点
  //  （详见 安全与反爬设计.md「防墙方案总表」）
  // ------------------------------------------------------------------

  /// 订阅域名（和面板 API 域名分开，只写 https://域名）。
  /// Xboard 下发的订阅地址连不上时，App 保留订阅路径、换成这里的域名重试。
  /// 每个订阅域名都要挂同一个 Worker（api-guard.js）。可以留空。
  static const List<String> subscribeBaseUrls = [
    // 'https://sub1.example.com',
  ];

  /// 引导配置的签名公钥（Ed25519，base64）。公钥不是秘密，可以直接写在下面，
  /// 也可以放 GitHub Secrets 的 CONFIG_PUBKEY（多个用英文逗号隔开，换密钥时
  /// 新旧一起放）。用 tools/xbconfig.py keygen 生成。为空 = 不用引导配置。
  static List<String> get configPublicKeys => [
    for (final k in const String.fromEnvironment('CONFIG_PUBKEY').split(','))
      if (k.trim().isNotEmpty) k.trim(),
    ..._configPublicKeysBuiltin,
  ];
  static const List<String> _configPublicKeysBuiltin = [
    // 'xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx=',
  ];

  /// 渠道 1：放引导配置的 DNS TXT 记录名。建议 2~3 个，分别放在不同注册商、
  /// 不同后缀、和面板 / 官网毫无关系的低调域名上，例如 '_c.abc-notes.top'。
  /// tools/xbconfig.py 和探测脚本会自动生成 / 更新这些记录。
  static const List<String> bootTxtNames = [
    // '_c.example-one.top',
    // '_c.example-two.xyz',
  ];

  /// 渠道 2：放引导配置文件（boot.txt）的静态地址，越分散越好：
  /// Cloudflare R2 / Pages（必须绑自定义域名，*.r2.dev / *.pages.dev 国内不通）、
  /// 阿里云 OSS 香港、腾讯云 COS 香港、Backblaze B2 等；Gitee / GitHub raw
  /// 可以当最后备用（Gitee 可能审核删除，GitHub raw 国内经常不通）。
  static const List<String> bootUrls = [
    // 'https://cfg.example-one.top/boot.txt',
    // 'https://xxx.oss-cn-hongkong.aliyuncs.com/boot.txt',
  ];

  /// 内置的 Cloudflare 优选 IP（域名解析不出来 / 连不上时直接连这些 IP，
  /// TLS 仍然用真实域名）。只在面板、订阅、引导配置域名都挂在 Cloudflare 上
  /// 时有用。引导配置里的 cf_ips 会排在这些前面。可以留空。
  static const List<String> builtinCfIps = [
    // '104.16.0.1',
  ];

  /// 直连全部失败、但加速已连上时，App 的请求改走内核本地专用端口经节点
  /// 出去（隧道兜底）。
  static const bool tunnelFallback = true;

  /// 引导节点（可选，默认关闭）：给「一个域名都连不上」的新用户用的备用通道。
  /// 只用来访问面板 / 订阅 / 引导配置域名，其他流量一律直连，不能拿来翻墙。
  /// 内容是一个 Clash 节点（JSON）的 base64，放 GitHub Secrets 的
  /// BOOTSTRAP_NODE，打包时注入。⚠️ 能被拆包提取，务必用便宜的独立中转、
  /// 限速限流量，详见文档。为空 = 不显示「备用通道」按钮。
  static const String bootstrapNode = String.fromEnvironment('BOOTSTRAP_NODE');

  /// 订阅刷新失败后的重试间隔（指数退避：1、2、4、8… 分钟，最多到这个值）
  static const Duration refreshRetryMax = Duration(minutes: 30);

  /// 面板域名用 DoH 解析（防 DNS 污染）。只在没连接加速时生效；
  /// 连接后面板请求按规则直连，由内核自己的 DNS 解析。
  static const bool useDohForPanel = true;

  /// DoH 服务器（RFC 8484，国内直连可用）。按顺序同时发起，谁先回用谁。
  static const List<String> dohServers = [
    'https://dns.alidns.com/dns-query',
    'https://doh.pub/dns-query',
    'https://223.5.5.5/dns-query',
  ];

  /// JSON 格式的 DNS 接口（只用来查引导配置的 TXT）。直接写 IP 的那几个
  /// 不依赖域名解析，DoH 域名本身被污染时也能用。
  static const List<String> dohJsonServers = [
    'https://223.5.5.5/resolve',
    'https://dns.alidns.com/resolve',
    'https://1.12.12.12/resolve',
    'https://doh.pub/resolve',
  ];

  /// 证书公钥固定（防中间人抓包改包）。填面板/订阅域名证书公钥的
  /// SHA-256（base64），可以填多个（当前 + 备用）。留空 = 关闭。
  /// ⚠️ 填错或证书换了公钥，App 会全部连不上，必须先看说明再开。
  static const List<String> certPins = [
    // 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
  ];

  /// 禁止截屏 / 录屏（目前只对 Android 生效，需要按说明改 MainActivity.kt）。
  /// 支付页会临时放开，方便用户保存 / 截图付款二维码。
  static const bool blockScreenshots = true;

  // ------------------------------------------------------------------
  //  支付（详见 安全与反爬设计.md「支付」）
  // ------------------------------------------------------------------

  /// 支付方式按「名称里包含的关键字」识别，用来排序、显示图标和付款提示。
  /// Xboard 后台添加支付方式时，名称请分别写「支付宝」「微信支付」「USDT」。
  static const List<String> alipayKeywords = ['支付宝', 'alipay'];
  static const List<String> wechatKeywords = ['微信', 'wechat', 'wxpay'];
  static const List<String> usdtKeywords = ['usdt', 'trc20', '泰达币', 'u币'];

  /// USDT 付款提示里显示的网络（和 BEpusdt 的交易类型一致）
  static const String usdtNetworkLabel = 'TRC20（波场 Tron）';

  /// 打开支付后，每 3 秒查一次订单，最多查多久（之后改成手动「我已支付」）
  static const Duration payPollingWindow = Duration(minutes: 15);

  /// 知识库语言（Xboard 后台知识库文章的语言字段）
  static const String knowledgeLanguage = 'zh-CN';

  // ------------------------------------------------------------------
  //  [A] 网络 / 内核 / 更新 / 防二次打包 / 统计（第 4 轮）
  // ------------------------------------------------------------------

  /// 地理数据（GeoIP / GeoSite）由 App 管理：签名引导配置里有 "geo" 时，
  /// 关掉内核自带的更新（默认从 GitHub 下、不校验），改成每 7 天从你的镜像
  /// 下载并校验 SHA-256。引导配置里没有 "geo" 时这个开关不起作用。
  static const bool geoManagedUpdate = true;

  /// 地理数据检查间隔（引导配置里 geo.version 变了会立即检查）。
  static const Duration geoUpdateInterval = Duration(days: 7);

  /// 订阅配置的国内 DNS 补丁（只补面板模板缺的，详见 core/config_patch.dart）。
  static const bool patchDnsForChina = true;

  /// 面板模板「完全没写 DNS」时注入的那段是否防 DNS 泄露：
  /// true = 国内域名走国内 DoH，其他域名走海外 DoH 且经节点（respect-rules）；
  /// false = 全部用国内 DoH（最简单、兼容性最好）。
  static const bool dnsLeakGuard = true;

  /// 内核用的国内 DoH（国内直连）
  static const List<String> coreDomesticDoh = [
    'https://dns.alidns.com/dns-query',
    'https://doh.pub/dns-query',
  ];

  /// 内核用的海外 DoH（写 IP，不需要先解析；经节点查询）
  static const List<String> coreForeignDoh = [
    'https://1.1.1.1/dns-query',
    'https://8.8.8.8/dns-query',
  ];

  /// 防二次打包：你的 Android 签名证书 SHA-256（64 位 hex，冒号可有可无；
  /// 换证书期间可以逗号分隔写两个）。放 GitHub Secrets 的 APP_CERT_SHA256，
  /// 打包时注入。为空 = 不检查。需要按 A-网络与内核.md 加原生代码。
  static const String appCertSha256 = String.fromEnvironment('APP_CERT_SHA256');

  /// 是否在请求头 X-Client-Risk 里带上 root / 模拟器 / Hook / 可调试 标记
  /// （只做统计，绝不拦截用户）。
  static const bool sendRiskSignals = true;

  /// 匿名故障统计（哪个域名 / 渠道连不上，不含 IP、账号、token）。
  /// 用户可以在「我的」里单独关闭。设为 false 则完全不发。
  static const bool telemetryEnabled = true;

  /// 崩溃上报（异常类型 + 堆栈前几帧 + 版本，不含异常消息文本）。默认关闭。
  static const bool crashReports = false;
  // @@SECTION_A_END@@

  // ------------------------------------------------------------------
  //  [B] 账号 / 界面 / 多语言 / iOS / 隐私（第 4 轮）
  // ------------------------------------------------------------------

  /// 首次打开 App 时显示 3 页简介（看过一次就不再显示）。
  static const bool onboardingEnabled = true;

  /// 隐私政策 / 用户协议的网页地址。留空 = 打开 App 内置的
  /// assets/xboard/privacy.md / terms.md（模板见 docs/隐私政策模板.md、用户协议模板.md）。
  /// 用户协议留空、但 Xboard 后台填了「服务条款 URL」时，用后台那个。
  static const String privacyPolicyUrl = '';
  static const String userAgreementUrl = '';

  /// 「注销账号」会以这个标题自动提交一张工单，后台按标题筛选处理。
  static const String accountDeletionTicketSubject = '【注销账号申请】';

  /// 「我的 → Telegram 绑定」：需要把订阅链接发给机器人（Xboard 的 /bind 命令），
  /// 所以会让用户复制一条含订阅链接的命令。不想让订阅链接出现在 App 外，就改成 false。
  static const bool telegramBindEnabled = true;

  /// 「我的 → 兑换礼品卡」（Xboard 新版礼品卡功能，后台没建礼品卡也不影响）。
  static const bool giftCardEnabled = true;

  /// 第 11 轮：App 内礼品卡商店（商店页「礼品卡」区域、「我的礼品卡」）。
  /// 还需要部署 cloudflare-worker/giftcard-shop.js 并在后台开启销售（见
  /// 礼品卡商店部署步骤.md）；没部署 / 没开时 App 里自动不显示，不用改这里。
  static const bool giftShopEnabled = true;

  /// 「iOS 使用说明」页的一键导入小火箭（Shadowrocket）。
  /// ⚠️ 导入后，这个用户在小火箭里能看到自己的订阅链接（含节点地址）。
  /// Worker（api-guard.js）还要设置 SUB_UA_ALLOW=Shadowrocket，否则小火箭拉不到订阅。
  static const bool iosImportEnabled = true;

  /// 小火箭 App Store 链接（国区没有，需要外区 Apple ID）。
  static const String shadowrocketAppStoreUrl =
      'https://apps.apple.com/us/app/shadowrocket/id932747118';

  /// 「其他设备」页的下载链接：(平台名, 下载地址)。地址留空的不显示。
  static const List<(String, String)> downloadLinks = [
    ('Android', ''),
    ('Windows', ''),
    ('macOS', ''),
    ('Linux', ''),
  ];

  /// Android「绕过国内常用应用」：打开后这些 App 不走代理（直连更快、
  /// 也不会触发银行 App 的风控）。包名不存在的会被系统忽略，可以随便加。
  static const List<String> chinaAppPackages = [
    'com.tencent.mm', // 微信
    'com.tencent.mobileqq', // QQ
    'com.eg.android.AlipayGphone', // 支付宝
    'com.taobao.taobao', // 淘宝
    'com.tmall.wireless', // 天猫
    'com.taobao.idlefish', // 闲鱼
    'com.jingdong.app.mall', // 京东
    'com.xunmeng.pinduoduo', // 拼多多
    'com.sankuai.meituan', // 美团
    'com.sankuai.meituan.takeoutnew', // 美团外卖
    'me.ele', // 饿了么
    'com.ss.android.ugc.aweme', // 抖音
    'com.smile.gifmaker', // 快手
    'tv.danmaku.bili', // 哔哩哔哩
    'com.xingin.xhs', // 小红书
    'com.sina.weibo', // 微博
    'com.baidu.BaiduMap', // 百度地图
    'com.autonavi.minimap', // 高德地图
    'com.sdu.didi.psnger', // 滴滴出行
    'com.MobileTicket', // 铁路12306
    'com.netease.cloudmusic', // 网易云音乐
    'com.tencent.qqmusic', // QQ 音乐
    'com.tencent.qqlive', // 腾讯视频
    'com.qiyi.video', // 爱奇艺
    'com.youku.phone', // 优酷
    'com.unionpay', // 云闪付
    'com.icbc', // 工商银行
    'com.chinamworld.main', // 建设银行
    'com.android.bankabc', // 农业银行
    'com.chinamworld.bocmbci', // 中国银行
    'cmb.pb', // 招商银行
    'com.bankcomm.Bankcomm', // 交通银行
    'com.yitong.mbank.psbc', // 邮储银行
  ];
  // @@SECTION_B_END@@

  // ------------------------------------------------------------------
  //  [C] 保活 / 通知 / 桌面（第 4 轮）
  // ------------------------------------------------------------------
  /// Android：第一次连接成功后弹「防止后台断开」引导（国产手机保活设置）。
  static const bool keepAliveGuide = true;

  /// 已经是「后台无限制」时是否仍然弹引导（自启动、锁定最近任务检测不到）。
  static const bool keepAlivePromptEvenIfWhitelisted = false;

  /// 连接成功后等多久再弹引导（别挡住连接成功的提示）
  static const Duration keepAlivePromptDelay = Duration(seconds: 2);

  /// 本地通知开关：到期提醒 / 流量不足 / 支付成功 / 新公告
  static const bool notifyExpiry = true;
  static const bool notifyTraffic = true;
  static const bool notifyOrderPaid = true;
  static const bool notifyNotices = true;

  /// 到期前几天提醒
  static const List<int> notifyExpiryDays = [3, 1];

  /// 剩余流量低于百分之几提醒
  static const int notifyLowTrafficPercent = 10;

  /// 桌面端（Windows / macOS）第一次打开时显示「首次使用说明」
  static const bool desktopFirstRunGuide = true;
  // @@SECTION_C_END@@

  // ------------------------------------------------------------------
  //  [R5-A] 「发现」页站点入口（API 中转站、发卡网、官网、TG 频道……）
  //  详见 docs/round5/A-站点入口.md。站点在 sites-admin 后台随时增删，不用重新打包。
  // ------------------------------------------------------------------

  /// 站点文档地址（sites-admin Worker 的自定义域名 + 可选静态副本 sites.txt）。
  /// 必须 https://，必须是自定义域名（*.workers.dev / *.pages.dev / *.r2.dev 国内打不开）。
  /// 引导配置里的 sites_url 和面板接口域名的 /api/v1/x/sites 会自动加入，不用写在这里。
  static const List<String> sitesUrls = [
    // 'https://sites.example.com/sites.json',
    // 'https://cfg.example-one.top/sites.txt',
  ];

  /// 是否也从面板接口域名拉取（/api/v1/x/sites，需要 api-guard.js 绑定 SITES_KV，见文档）。
  static const bool sitesViaApi = true;

  /// 站点文档的签名公钥（Ed25519，base64）。放 GitHub Secrets 的 SITES_PUBKEY
  /// （多个用英文逗号隔开，换密钥时新旧一起放），用 tools/xbconfig.py sites-keygen 生成。
  /// 为空时退回用引导配置的公钥 CONFIG_PUBKEY —— 不推荐：sites-admin Worker 必须
  /// 拿着站点私钥在线签名，而引导配置私钥应该一直离线保管，两把分开更安全。
  static List<String> get sitesPublicKeys {
    final own = [
      for (final k in const String.fromEnvironment('SITES_PUBKEY').split(','))
        if (k.trim().isNotEmpty) k.trim(),
    ];
    return own.isNotEmpty ? own : configPublicKeys;
  }

  /// 「发现」页打开时，距离上次刷新超过这个时间就自动刷新一次。
  static const Duration sitesRefreshInterval = Duration(minutes: 10);

  /// 内置的兜底站点（所有渠道都拿不到、本机也没有缓存时显示）。字段和后台一样：
  /// id, name, url(https), group, icon(emoji / https 图片 / 留空自动), desc, badge,
  /// color('#RRGGBB'), open('inapp' | 'external'), needs_proxy(bool),
  /// visibility('all' | 'login' | 'paid'), platform('all' | 'android' | 'desktop'), featured(bool)
  /// TODO(打包前): 把 example.com 换成你自己的网址，或者整个列表留空 []。
  static const List<Map<String, Object>> builtinSites = [
    {
      'id': 'builtin_api',
      'group': 'builtin_main',
      'name': 'API 中转站',
      'url': 'https://example.com', // TODO 换成你的 API 中转站地址
      'icon': '🔌',
      'desc': 'AI 接口中转，按量计费',
      'badge': '热门',
      'open': 'external',
    },
    {
      'id': 'builtin_shop',
      'group': 'builtin_main',
      'name': '发卡网',
      'url': 'https://example.com', // TODO 换成你的发卡网地址
      'icon': '🛒',
      'desc': '账号 / 会员 / 礼品卡',
      'open': 'external',
    },
    {
      'id': 'builtin_tg',
      'group': 'builtin_main',
      'name': 'Telegram 频道',
      'url': 'https://example.com', // TODO 换成 https://t.me/你的频道
      'icon': '✈️',
      'desc': '公告 / 优惠第一时间通知',
      'open': 'external',
      'needs_proxy': true,
    },
  ];
  static const List<Map<String, Object>> builtinSiteGroups = [
    {'id': 'builtin_main', 'name': '推荐'},
  ];
  // @@SECTION_R5A_END@@

  // ------------------------------------------------------------------
  //  [R6] 带锁的高级节点：低价套餐用户也能看到高级节点（灰色 + 锁），
  //  点一下提示「升级 xx 套餐解锁」，买完自动解锁。详见 docs/round6/带锁节点.md。
  //  节点目录由 sites-admin Worker 发布（和站点列表同一个 Worker、同一把签名密钥）。
  // ------------------------------------------------------------------

  /// 总开关：false = 节点列表只显示自己能用的节点（和以前一样）。
  static const bool showLockedNodes = true;

  /// 节点目录地址。留空 = 自动用 sitesUrls 里 sites-admin Worker 的域名 + /nodes.json
  /// （例如 https://sites.example.com/sites.json → https://sites.example.com/nodes.json）。
  /// 引导配置里的 nodes_url 和面板接口域名的 /api/v1/x/nodes 会自动加入。
  static const List<String> nodeCatalogUrls = [
    // 'https://sites.example.com/nodes.json',
  ];

  /// 是否也从面板接口域名拉取（/api/v1/x/nodes，需要 api-guard.js 绑定 SITES_KV）。
  static const bool nodeCatalogViaApi = true;

  /// 节点目录的签名公钥：默认和站点列表相同（SITES_PUBKEY），不用另外配置。
  static List<String> get nodeCatalogPublicKeys => sitesPublicKeys;

  /// 套餐卡片上显示「包含 N 个节点 · 解锁 IPLC」（来自节点目录）。
  static const bool planCardNodeStats = true;
  // @@SECTION_R6_END@@
}
