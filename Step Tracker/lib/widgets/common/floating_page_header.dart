import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../core/theme/app_colors_extension.dart';

/// Wraps a scrollable body and a top [header] in a clipped stack so that:
/// - At the top of the page, the body starts right below [headerHeight].
/// - Scrolling content up (swiping up) smoothly hides the header off-screen.
/// - Scrolling back down (swiping down), even slightly, immediately reveals
///   the full header at the top of the screen.
class FloatingScrollHeaderLayout extends StatefulWidget {
  final double headerHeight;
  final Widget header;
  final Widget Function(BuildContext context, double topInset) bodyBuilder;
  final bool alwaysShowDivider;

  const FloatingScrollHeaderLayout({
    super.key,
    required this.headerHeight,
    required this.header,
    required this.bodyBuilder,
    this.alwaysShowDivider = false,
  });

  @override
  State<FloatingScrollHeaderLayout> createState() =>
      _FloatingScrollHeaderLayoutState();
}

class _FloatingScrollHeaderLayoutState
    extends State<FloatingScrollHeaderLayout> {
  bool _showHeader = true;
  bool _isScrolled = false;

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical) {
      return false;
    }

    final pixels = notification.metrics.pixels;
    final nowScrolled = pixels > 8.0;

    bool nextShow = _showHeader;

    if (pixels <= 12.0) {
      nextShow = true;
    } else if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0.0;
      if (delta > 1.5 && pixels > 24.0) {
        nextShow = false;
      } else if (delta < -1.5) {
        nextShow = true;
      }
    } else if (notification is UserScrollNotification) {
      if (notification.direction == ScrollDirection.forward) {
        nextShow = true;
      }
    }

    if (nextShow != _showHeader || nowScrolled != _isScrolled) {
      setState(() {
        _showHeader = nextShow;
        _isScrolled = nowScrolled;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final showDivider = widget.alwaysShowDivider || _isScrolled;

    return ClipRect(
      child: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: _onScrollNotification,
            child: widget.bodyBuilder(context, widget.headerHeight),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            top: _showHeader ? 0 : -widget.headerHeight,
            left: 0,
            right: 0,
            height: widget.headerHeight,
            child: IgnorePointer(
              ignoring: !_showHeader,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                decoration: BoxDecoration(
                  color: _isScrolled
                      ? colors.background.withValues(alpha: 0.96)
                      : Colors.transparent,
                  border: showDivider
                      ? Border(
                          bottom: BorderSide(
                            color: colors.cardBorder.withValues(alpha: 0.5),
                            width: 0.8,
                          ),
                        )
                      : null,
                  boxShadow: _isScrolled && !isDark
                      ? [
                          BoxShadow(
                            color: const Color(0x0D0B2A17),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: widget.header,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Consistent circular header action/back button matching Light & Dark theme tokens.
class HeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final double size;
  final double iconSize;
  final String? tooltip;
  final List<BoxShadow>? boxShadow;

  const HeaderCircleButton({
    super.key,
    required this.icon,
    this.onTap,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.size = 40,
    this.iconSize = 20,
    this.tooltip,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = backgroundColor ?? colors.circleButtonBg;
    final fg = iconColor ?? colors.circleButtonIcon;
    final border = borderColor ?? (isDark ? colors.cardBorder : null);

    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: border != null ? Border.all(color: border, width: 1.0) : null,
            boxShadow: boxShadow ?? (isDark ? null : colors.cardShadow),
          ),
          child: Center(
            child: Icon(icon, size: iconSize, color: fg),
          ),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Clean sub-page header with a circular back button, bold Outfit title,
/// optional subtitle, and optional trailing widget.
class SubPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? leadingExtra;
  final Widget? trailing;

  const SubPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.leadingExtra,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          HeaderCircleButton(
            icon: Icons.arrow_back_rounded,
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
            tooltip: 'Back',
          ),
          if (leadingExtra != null) ...[
            const SizedBox(width: 12),
            leadingExtra!,
          ],
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                      fontFamily: 'Outfit',
                      letterSpacing: -0.3,
                    ),
                    maxLines: 1,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                      fontFamily: 'Inter',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 10),
            trailing!,
          ],
        ],
      ),
    );
  }
}
