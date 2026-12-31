// Round 5 UI kit: extra building blocks on top of theme.dart / widgets.dart
// (those two are the frozen contract; everything here is additive).
//
//   XbGroup / XbTile        grouped menu list (iOS-settings style card)
//   XbKV                    label  ......  value row (orders / checkout)
//   XbRing / XbRingPainter  circular progress ring (traffic, countdown)
//   XbHero                  gradient header block with rounded bottom
//   XbPill                  small neutral chip
//   XbStatTile              number + label tile (我的 page stats)
//   XbStatusPill            coloured dot + text
//   nodeFlag(name)          flag emoji derived from a node name (or null)

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import 'widgets.dart';

// ------------------------------------------------------------ menu groups

/// Card that stacks [children] with hairline dividers between them.
class XbGroup extends StatelessWidget {
  const XbGroup(this.children, {super.key, this.title});

  final List<Widget> children;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(
          Divider(height: 1, thickness: 1, indent: 64, color: x.border),
        );
      }
      items.add(children[i]);
    }
    final card = XbCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(XbRadius.lg),
        child: Column(mainAxisSize: MainAxisSize.min, children: items),
      ),
    );
    if (title == null) return card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, XbSpace.lg, 6, XbSpace.sm),
          child: Text(title!, style: XbText.caption(context)),
        ),
        card,
      ],
    );
  }
}

/// One row of an [XbGroup]: tinted icon tile, title, optional subtitle,
/// trailing (defaults to a chevron when tappable).
class XbTile extends StatelessWidget {
  const XbTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.color,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? color;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final c = danger ? x.danger : (color ?? x.primary);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: XbSpace.lg,
          vertical: XbSpace.md,
        ),
        child: Row(
          children: [
            XbIconTile(icon, color: c, size: 36),
            const SizedBox(width: XbSpace.md + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: XbText.body(context).copyWith(
                      fontWeight: FontWeight.w500,
                      color: danger ? x.danger : x.text,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: XbText.caption(context)),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              Icon(Icons.chevron_right, color: x.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- key/value

class XbKV extends StatelessWidget {
  const XbKV(this.label, this.value, {super.key, this.valueStyle, this.emph});

  final String label;
  final String value;
  final TextStyle? valueStyle;

  /// Big brand-coloured value (totals).
  final bool? emph;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final style = emph == true
        ? XbText.number(context, size: 22).copyWith(color: x.primary)
        : (valueStyle ?? XbText.body(context));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(label, style: XbText.body(context).copyWith(color: x.textMuted)),
          const SizedBox(width: XbSpace.lg),
          Expanded(
            child: Text(value, style: style, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ ring

class XbRingPainter extends CustomPainter {
  XbRingPainter({
    required this.progress,
    required this.track,
    required this.colors,
    this.stroke = 10,
    this.startAngle = -math.pi / 2,
  });

  /// 0..1
  final double progress;
  final Color track;
  final List<Color> colors;
  final double stroke;
  final double startAngle;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(r, 0, math.pi * 2, false, base);
    final p = progress.clamp(0.0, 1.0);
    if (p <= 0) return;
    final sweep = math.pi * 2 * p;
    final fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    if (colors.length > 1) {
      fg.shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: colors,
        transform: GradientRotation(startAngle),
      ).createShader(rect);
    } else {
      fg.color = colors.first;
    }
    canvas.drawArc(r, startAngle, sweep, false, fg);
  }

  @override
  bool shouldRepaint(XbRingPainter old) =>
      old.progress != progress ||
      old.track != track ||
      old.stroke != stroke ||
      old.colors.length != colors.length ||
      !List.generate(
        colors.length,
        (i) => colors[i] == old.colors[i],
      ).every((e) => e);
}

/// Animated ring with a centred child.
class XbRing extends StatelessWidget {
  const XbRing({
    super.key,
    required this.progress,
    this.size = 96,
    this.stroke = 10,
    this.colors,
    this.child,
  });

  final double progress;
  final double size;
  final double stroke;
  final List<Color>? colors;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
      duration: XbMotion.slow,
      curve: XbMotion.curve,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: XbRingPainter(
            progress: v,
            track: x.surfaceAlt,
            colors: colors ?? [x.primary, x.accent, x.primary],
            stroke: stroke,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ hero

/// Brand-gradient header with rounded bottom corners and soft decorative
/// circles. Put white content inside.
class XbHero extends StatelessWidget {
  const XbHero({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 20, 20, 28),
    this.radius = XbRadius.xl,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: x.brandGradient),
        child: Stack(
          children: [
            Positioned(right: -40, top: -50, child: _bubble(170, 0.10)),
            Positioned(left: -30, bottom: -60, child: _bubble(140, 0.07)),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }

  static Widget _bubble(double s, double a) => Container(
    width: s,
    height: s,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: a),
    ),
  );
}

// ----------------------------------------------------------------- chips

class XbPill extends StatelessWidget {
  const XbPill(this.text, {super.key, this.icon, this.color});

  final String text;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final fg = color ?? x.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color == null ? x.surfaceAlt : fg.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(XbRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: color == null ? x.text : fg,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class XbStatusPill extends StatelessWidget {
  const XbStatusPill(this.text, {super.key, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(XbRadius.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

/// Stat tile: muted label on top, big number below, optional icon.
class XbStatTile extends StatelessWidget {
  const XbStatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.color,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.xb.primary;
    return XbCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          if (icon != null) ...[
            XbIconTile(icon!, color: c, size: 38),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: XbText.caption(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(value, style: XbText.number(context, size: 17)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Centered small spinner card used by blocking dialogs.
class XbBusyCard extends StatefulWidget {
  const XbBusyCard({super.key, this.onCancel, this.cancelAfter});

  /// Shown as a 「取消」 button once [cancelAfter] passed (slow requests).
  final VoidCallback? onCancel;
  final Duration? cancelAfter;

  @override
  State<XbBusyCard> createState() => _XbBusyCardState();
}

class _XbBusyCardState extends State<XbBusyCard> {
  Timer? _timer;
  bool _showCancel = false;

  @override
  void initState() {
    super.initState();
    final after = widget.cancelAfter;
    if (widget.onCancel != null && after != null) {
      _timer = Timer(after, () {
        if (mounted) setState(() => _showCancel = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final card = Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: x.surface,
        borderRadius: BorderRadius.circular(XbRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: SizedBox(
        width: 30,
        height: 30,
        child: CircularProgressIndicator(strokeWidth: 3, color: x.primary),
      ),
    );
    if (!_showCancel) return Center(child: card);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          card,
          const SizedBox(height: 12),
          Material(
            color: x.surface,
            borderRadius: BorderRadius.circular(XbRadius.lg),
            child: TextButton(
              onPressed: widget.onCancel,
              child: Text(tr('取消')),
            ),
          ),
        ],
      ),
    );
  }
}

/// Generic list skeleton (loading state of AsyncPage).
class XbListSkeleton extends StatelessWidget {
  const XbListSkeleton({super.key, this.rows = 5});

  final int rows;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.all(XbSpace.lg),
    children: [
      for (var i = 0; i < rows; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: XbSpace.md),
          child: XbCard(
            child: Row(
              children: [
                const XbSkeleton(width: 40, height: 40, radius: XbRadius.md),
                const SizedBox(width: XbSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      XbSkeleton(width: i.isEven ? 160 : 120, height: 14),
                      const SizedBox(height: XbSpace.sm),
                      const XbSkeleton(width: 90, height: 11),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

// ----------------------------------------------------------------- flags

const _flagKeywords = <String, List<String>>{
  'HK': ['香港', 'hong kong', 'hongkong', '港'],
  'TW': ['台湾', '臺灣', '台灣', 'taiwan', '台北', '新北'],
  'JP': ['日本', 'japan', '东京', '東京', 'tokyo', '大阪', 'osaka'],
  'SG': ['新加坡', 'singapore', '狮城', '獅城'],
  'US': [
    '美国',
    '美國',
    'united states',
    'america',
    '洛杉矶',
    '洛杉磯',
    'los angeles',
    '圣何塞',
    'san jose',
    '硅谷',
    '纽约',
    'new york',
    '西雅图',
    'seattle',
    '芝加哥',
    'chicago',
    '达拉斯',
    'dallas',
  ],
  'KR': ['韩国', '韓國', 'korea', '首尔', '首爾', 'seoul', '春川'],
  'GB': ['英国', '英國', 'united kingdom', 'britain', '伦敦', 'london'],
  'DE': ['德国', '德國', 'germany', '法兰克福', 'frankfurt'],
  'FR': ['法国', '法國', 'france', '巴黎', 'paris'],
  'NL': ['荷兰', '荷蘭', 'netherlands', '阿姆斯特丹', 'amsterdam'],
  'RU': ['俄罗斯', '俄羅斯', 'russia', '莫斯科', 'moscow'],
  'CA': ['加拿大', 'canada', '多伦多', 'toronto', '温哥华', 'vancouver'],
  'AU': ['澳大利亚', '澳洲', 'australia', '悉尼', 'sydney'],
  'IN': ['印度', 'india', '孟买', 'mumbai'],
  'MY': ['马来西亚', '馬來西亞', 'malaysia', '吉隆坡'],
  'TH': ['泰国', '泰國', 'thailand', '曼谷'],
  'VN': ['越南', 'vietnam'],
  'PH': ['菲律宾', '菲律賓', 'philippines'],
  'ID': ['印尼', '印度尼西亚', 'indonesia', '雅加达'],
  'TR': ['土耳其', 'turkey', 'türkiye'],
  'AE': ['阿联酋', '迪拜', 'dubai', 'uae'],
  'BR': ['巴西', 'brazil'],
  'AR': ['阿根廷', 'argentina'],
  'MO': ['澳门', '澳門', 'macau', 'macao'],
  'CN': ['中国', '回国', '国内', 'china'],
};

/// ISO codes accepted as standalone tokens ("HK 01", "JP-Tokyo", "[US]").
const _isoTokens = {
  'HK', 'TW', 'JP', 'SG', 'US', 'KR', 'UK', 'GB', 'DE', 'FR', 'NL', 'RU', //
  'CA', 'AU', 'IN', 'MY', 'TH', 'VN', 'PH', 'TR', 'AE', 'BR', 'AR', 'MO',
};

String _isoToFlag(String iso) {
  final cc = iso == 'UK' ? 'GB' : iso;
  return String.fromCharCodes(cc.codeUnits.map((c) => 0x1F1E6 + c - 65));
}

/// Flag emoji for a node name, or null (caller shows a globe icon).
String? nodeFlag(String name) {
  // Already has a flag emoji (two regional indicators)?
  final runes = name.runes.toList();
  for (var i = 0; i + 1 < runes.length; i++) {
    final a = runes[i], b = runes[i + 1];
    if (a >= 0x1F1E6 && a <= 0x1F1FF && b >= 0x1F1E6 && b <= 0x1F1FF) {
      return String.fromCharCodes([a, b]);
    }
  }
  final lower = name.toLowerCase();
  // ISO token first ("HK", "JP"): exact word, so "HKT" doesn't match.
  for (final m in RegExp(
    r'(?<![A-Za-z])[A-Z]{2}(?![A-Za-z])',
  ).allMatches(name)) {
    final t = m.group(0)!;
    if (_isoTokens.contains(t)) return _isoToFlag(t);
  }
  for (final e in _flagKeywords.entries) {
    if (e.value.any(lower.contains)) return _isoToFlag(e.key);
  }
  return null;
}

/// Name without a leading flag emoji (avoid showing the flag twice).
String stripFlag(String name) {
  final runes = name.runes.toList();
  if (runes.length >= 2 &&
      runes[0] >= 0x1F1E6 &&
      runes[0] <= 0x1F1FF &&
      runes[1] >= 0x1F1E6 &&
      runes[1] <= 0x1F1FF) {
    return String.fromCharCodes(runes.skip(2)).trim();
  }
  return name;
}

/// Flag in a round tile, or a globe icon fallback.
class XbFlag extends StatelessWidget {
  const XbFlag(this.nodeName, {super.key, this.size = 36});

  final String? nodeName;
  final double size;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final f = nodeName == null ? null : nodeFlag(nodeName!);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: x.surfaceAlt, shape: BoxShape.circle),
      child: f == null
          ? Icon(Icons.public, size: size * 0.55, color: x.primary)
          : Text(f, style: TextStyle(fontSize: size * 0.55, height: 1.1)),
    );
  }
}
