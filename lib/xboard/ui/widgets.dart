// Round 5 shared widgets (contract file).
//
// PUBLIC CONSTRUCTORS ARE FROZEN for round 5 (other files use them).
// Visual internals may be polished freely.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import 'theme.dart';

export 'theme.dart';

/// Light haptic tick for primary actions (no-op on desktop).
void xbHaptic() => HapticFeedback.selectionClick();

/// Rounded surface card with border/shadow; optional tap + gradient.
class XbCard extends StatelessWidget {
  const XbCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(XbSpace.lg),
    this.onTap,
    this.gradient,
    this.color,
    this.radius = XbRadius.lg,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final br = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? x.surface) : null,
        gradient: gradient,
        borderRadius: br,
        border: gradient == null ? Border.all(color: x.border) : null,
        boxShadow: x.cardShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: br,
          onTap: onTap == null
              ? null
              : () {
                  xbHaptic();
                  onTap!();
                },
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Small pill badge ("热门" / "新" / "优惠" / "推荐").
class XbBadge extends StatelessWidget {
  const XbBadge(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  /// Maps common badge words to colours.
  static Color colorFor(BuildContext context, String text) {
    final x = context.xb;
    if (text.contains('热') || text.toLowerCase().contains('hot')) {
      return x.danger;
    }
    if (text.contains('新') || text.toLowerCase().contains('new')) {
      return x.info;
    }
    if (text.contains('惠') || text.contains('折')) return x.warning;
    return x.primary;
  }

  @override
  Widget build(BuildContext context) {
    final c = color ?? colorFor(context, text);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(XbRadius.pill),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c),
      ),
    );
  }
}

/// Section header with optional trailing action.
class XbSectionHeader extends StatelessWidget {
  const XbSectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, XbSpace.lg, 4, XbSpace.sm),
    child: Row(
      children: [
        Expanded(child: Text(title, style: XbText.subtitle(context))),
        ?trailing,
      ],
    ),
  );
}

/// Shimmer-free skeleton block (pulsing opacity).
class XbSkeleton extends StatefulWidget {
  const XbSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = XbRadius.sm,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  State<XbSkeleton> createState() => _XbSkeletonState();
}

class _XbSkeletonState extends State<XbSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: Tween(begin: 0.45, end: 1.0).animate(_c),
    child: Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: context.xb.surfaceAlt,
        borderRadius: BorderRadius.circular(widget.radius),
      ),
    ),
  );
}

/// Empty state: icon in a soft circle, title, optional subtitle + action.
class XbEmpty extends StatelessWidget {
  const XbEmpty({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(XbSpace.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: x.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: x.primary),
            ),
            const SizedBox(height: XbSpace.lg),
            Text(
              title,
              style: XbText.subtitle(context),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: XbSpace.xs),
              Text(
                subtitle!,
                style: XbText.caption(context),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: XbSpace.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Error state with retry.
class XbError extends StatelessWidget {
  const XbError({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => XbEmpty(
    icon: Icons.cloud_off_outlined,
    title: message,
    action: onRetry == null
        ? null
        : OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size(120, 44)),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(tr('重试')),
          ),
  );
}

/// Centers content with max width on wide screens + standard padding.
class XbContent extends StatelessWidget {
  const XbContent({
    super.key,
    required this.child,
    this.maxWidth = XbSpace.maxContent,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    // Fill the available width up to [maxWidth] (Align alone loosened the
    // constraints, so short articles rendered as a narrow card - QA shots).
    builder: (context, c) => Align(
      alignment: Alignment.topCenter,
      child: c.hasBoundedWidth
          ? SizedBox(
              width: c.maxWidth < maxWidth ? c.maxWidth : maxWidth,
              child: child,
            )
          : ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: child,
            ),
    ),
  );
}

/// Square icon tile (soft tinted background).
class XbIconTile extends StatelessWidget {
  const XbIconTile(this.icon, {super.key, this.color, this.size = 40});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.xb.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: c, size: size * 0.55),
    );
  }
}
