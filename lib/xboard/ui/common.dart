import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../brand_config.dart';
import '../l10n/strings.dart';
import 'kit.dart';
import 'widgets.dart';

export '../l10n/strings.dart';
export 'kit.dart';
export 'widgets.dart';

/// 深色 / 浅色：跟随系统（默认）或手动（我的 → 外观）。
class ThemePref extends ChangeNotifier {
  ThemePref._();

  static final ThemePref instance = ThemePref._();
  static const _kPref = 'xboard.theme_mode';

  ThemeMode mode = ThemeMode.system;
  bool loaded = false;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      mode = switch (prefs.getString(_kPref)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {}
    loaded = true;
    notifyListeners();
  }

  Future<void> set(ThemeMode value) async {
    mode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPref, value.name);
  }

  Brightness resolve(Brightness platform) => switch (mode) {
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
    ThemeMode.system => platform,
  };
}

/// Whole-app theme. Delegates to the round-5 design system (ui/theme.dart),
/// which derives every colour from [BrandConfig.primaryColor].
ThemeData xboardTheme(Brightness brightness) => xbThemeData(brightness);

String formatBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var v = bytes.toDouble();
  var i = 0;
  while (v >= 1024 && i < units.length - 1) {
    v /= 1024;
    i++;
  }
  return '${v.toStringAsFixed(v >= 100 || i == 0 ? 0 : 2)} ${units[i]}';
}

/// 网速：bytes per second -> "1.2 MB/s"
/// In Persian / Arabic the value is wrapped in an LTR isolate so it reads
/// "2.50 MB/s", not "MB/s 2.50".
String formatSpeed(num bytesPerSecond) {
  final s = '${formatBytes(bytesPerSecond.toInt())}/s';
  return XLocale.instance.isRtl ? '\u2066$s\u2069' : s;
}

/// 连接时长 -> "01:02:03"（超过一天显示 "2天 01:02:03"）
String formatDuration(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final hms =
      '${two(d.inHours % 24)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  return d.inDays > 0 ? tr('{0}天 {1}', [d.inDays, hms]) : hms;
}

/// Xboard amounts are integer cents.
/// Round 7: the currency stays the panel's; only the decimal separator
/// follows the language (¥25.00 / ¥25,00).
String money(int cents) =>
    '${BrandConfig.currencySymbol}${trDecimal(cents / 100)}';

/// Round 7: date order follows the language (2027-01-26 / Jan 26, 2027 /
/// 26.01.2027 …), Gregorian calendar everywhere.
String formatDate(DateTime? d, {bool withTime = false}) {
  if (d == null) return tr('长期有效');
  return trDate(d, withTime: withTime);
}

/// Very small HTML -> text cleanup for notices / plan descriptions /
/// knowledge articles (Xboard stores HTML or markdown).
String plainText(String html) {
  var s = html
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</(p|div|li|h\d)>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"');
  // markdown: drop heading hashes / bold markers / image syntax
  s = s
      .replaceAll(RegExp(r'^#{1,6}\s*', multiLine: true), '')
      .replaceAll('**', '')
      .replaceAll(RegExp(r'!\[[^\]]*\]\([^)]*\)'), '');
  return s.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

Future<void> openUrl(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  var ok = false;
  if (uri != null) {
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
  if (!ok) {
    if (context.mounted) toast(context, tr('无法打开链接，已复制到剪贴板'));
    await Clipboard.setData(ClipboardData(text: url));
  }
}

void toast(BuildContext context, String msg) {
  // clearSnackBars, not hideCurrentSnackBar: queued in-app notices (6 s
  // each) used to hold back the answer to what the user just did.
  ScaffoldMessenger.maybeOf(context)
    ?..clearSnackBars()
    ..showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
}

Future<void> copyText(
  BuildContext context,
  String text, [
  String? label,
]) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) toast(context, tr('{0}已复制', [label ?? tr('内容')]));
}

/// Run [task] with a blocking spinner; shows the error as a toast.
///
/// Scenario round: the spinner is its own route and only that route is
/// closed afterwards (before, Android back could dismiss the spinner and the
/// final pop() then closed the page underneath). Back is blocked while the
/// task runs; after [cancelAfter] a 「取消」 button lets the user stop waiting
/// (slow panel) — the request finishes in the background, its result is
/// ignored and the page refreshes on the next sync.
Future<T?> runBusy<T>(
  BuildContext context,
  Future<T> Function() task, {
  Duration cancelAfter = const Duration(seconds: 8),
}) async {
  final nav = Navigator.of(context);
  var abandoned = false;
  late final DialogRoute<void> route;
  route = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    themes: InheritedTheme.capture(from: context, to: nav.context),
    builder: (_) => PopScope(
      canPop: false,
      child: XbBusyCard(
        cancelAfter: cancelAfter,
        onCancel: () {
          abandoned = true;
          _closeRoute(nav, route);
          if (context.mounted) toast(context, tr('已停止等待，结果稍后会自动更新'));
        },
      ),
    ),
  );
  unawaited(nav.push(route));
  try {
    final r = await task();
    if (abandoned) return null;
    _closeRoute(nav, route);
    return r;
  } catch (e) {
    if (abandoned) return null;
    _closeRoute(nav, route);
    if (context.mounted) toast(context, '$e');
    return null;
  }
}

void _closeRoute(NavigatorState nav, Route<dynamic> route) {
  if (!nav.mounted || !route.isActive) return;
  if (route.isCurrent) {
    nav.pop();
  } else {
    nav.removeRoute(route);
  }
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String message, {
  String? ok,
}) async {
  final r = await showDialog<bool>(
    useRootNavigator: false,
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(tr('取消')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 40)),
          onPressed: () => Navigator.pop(c, true),
          child: Text(ok ?? tr('确定')),
        ),
      ],
    ),
  );
  return r ?? false;
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 72});
  final double size;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final r = BorderRadius.circular(size * 0.26);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: size >= 56
            ? [
                BoxShadow(
                  color: x.primary.withValues(alpha: 0.30),
                  blurRadius: size * 0.35,
                  offset: Offset(0, size * 0.10),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Image.asset(
          BrandConfig.logoAsset,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            width: size,
            height: size,
            decoration: BoxDecoration(gradient: x.brandGradient),
            alignment: Alignment.center,
            child: Text(
              BrandConfig.appName.characters.first,
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.45,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Simple loader for "fetch then show" pages with pull-to-refresh.
class AsyncPage<T> extends StatefulWidget {
  const AsyncPage({super.key, required this.load, required this.builder});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, VoidCallback reload)
  builder;

  @override
  State<AsyncPage<T>> createState() => _AsyncPageState<T>();
}

class _AsyncPageState<T> extends State<AsyncPage<T>> {
  late Future<T> _future = _start();

  // The FutureBuilder only listens from the next frame; a request that
  // fails before that (offline: instantly) was reported as an uncaught
  // error. ignore() marks it handled; the builder still gets the error.
  Future<T> _start() => widget.load()..ignore();

  // Block body: an arrow would return the Future from the setState
  // callback (debug assertion -> 重试 / 下拉刷新 threw).
  void _reload() => setState(() {
    _future = _start();
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        final Widget child;
        if (snap.connectionState != ConnectionState.done) {
          child = const XbListSkeleton(key: ValueKey('loading'));
        } else if (snap.hasError) {
          child = XbError(
            key: const ValueKey('error'),
            message: '${snap.error}',
            onRetry: _reload,
          );
        } else {
          child = RefreshIndicator(
            key: const ValueKey('data'),
            onRefresh: () async => _reload(),
            child: widget.builder(context, snap.data as T, _reload),
          );
        }
        return AnimatedSwitcher(duration: XbMotion.normal, child: child);
      },
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) =>
      XbSectionHeader(text, trailing: trailing);
}

class EmptyHint extends StatelessWidget {
  const EmptyHint(this.text, {super.key});
  final String text;

  /// Scrollable so pull-to-refresh still works on empty lists.
  @override
  Widget build(BuildContext context) => ListView(
    children: [
      const SizedBox(height: 72),
      XbEmpty(icon: Icons.inbox_outlined, title: text),
    ],
  );
}

/// Any support channel configured in brand_config.dart?
bool get hasSupport =>
    BrandConfig.supportUrl.isNotEmpty ||
    BrandConfig.supportQQ.isNotEmpty ||
    BrandConfig.supportWeChat.isNotEmpty ||
    BrandConfig.supportEmail.isNotEmpty;

/// 联系客服：Telegram / QQ / 微信 / 邮箱。链接就打开，号码就复制。
Future<void> showSupportSheet(BuildContext context) async {
  final items = <(IconData, String, String)>[
    if (BrandConfig.supportUrl.isNotEmpty)
      (Icons.send_outlined, tr('在线客服 / Telegram'), BrandConfig.supportUrl),
    if (BrandConfig.supportQQ.isNotEmpty)
      (Icons.groups_outlined, tr('QQ 群'), BrandConfig.supportQQ),
    if (BrandConfig.supportWeChat.isNotEmpty)
      (Icons.chat_outlined, tr('微信客服'), BrandConfig.supportWeChat),
    if (BrandConfig.supportEmail.isNotEmpty)
      (Icons.mail_outline, tr('邮箱'), BrandConfig.supportEmail),
  ];
  if (items.length == 1 && items.first.$3.startsWith('http')) {
    return openUrl(context, items.first.$3);
  }
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (icon, label, value) in items)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: XbIconTile(icon, size: 38),
              title: Text(label),
              subtitle: value.startsWith('http') ? null : Text(value),
              trailing: Text(value.startsWith('http') ? tr('打开') : tr('复制')),
              onTap: () {
                Navigator.pop(c);
                if (value.startsWith('http')) {
                  openUrl(context, value);
                } else {
                  copyText(context, value, label);
                }
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
