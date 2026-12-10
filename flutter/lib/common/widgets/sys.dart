// Small building blocks for the redesign, used across desktop and mobile so
// spacing, corners and hover states are fixed in one place.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common.dart';

/// A grouped plate, like a section of a Mac or iPhone settings form.
/// Rows inside are split by hairlines, inset from the leading edge.
class Plate extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final double? radius;
  const Plate(
      {Key? key, required this.children, this.margin, this.color, this.radius})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i < children.length - 1) {
        rows.add(Divider(
            height: 1,
            thickness: 0.5,
            indent: isMobile ? 16 : 12,
            color: Sys.separator));
      }
    }
    return Container(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color ?? Sys.raised,
        borderRadius: BorderRadius.circular(radius ?? Sys.cardRadius),
      ),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows),
    );
  }
}

/// A small caption over a group, in sentence case.
class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionLabel(this.text, {Key? key, this.trailing}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(isMobile ? 16 : 4, 0, 4, isMobile ? 8 : 6),
      child: Row(
        children: [
          Expanded(
            child: Text(text,
                style: TextStyle(
                    fontSize: isMobile ? 13 : 11,
                    fontWeight: FontWeight.w500,
                    color: Sys.label2)),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// An icon-only button with a quiet circular hover, and a tooltip.
class SysIconButton extends StatefulWidget {
  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;
  final void Function(TapDownDetails)? onTapDown;
  final double size;
  final double iconSize;
  final Color? color;
  final bool filled;
  const SysIconButton(
      {Key? key,
      required this.icon,
      this.tooltip,
      this.onPressed,
      this.onTapDown,
      this.size = 28,
      this.iconSize = 16,
      this.color,
      this.filled = false})
      : super(key: key);

  @override
  State<SysIconButton> createState() => _SysIconButtonState();
}

class _SysIconButtonState extends State<SysIconButton> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final bg = widget.filled
        ? (_hover ? Sys.fill2 : Sys.fill)
        : (_down ? Sys.fill2 : (_hover ? Sys.fill : Colors.transparent));
    Widget w = MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) {
          setState(() => _down = true);
          widget.onTapDown?.call(d);
        },
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(widget.icon,
              size: widget.iconSize,
              color: enabled
                  ? (widget.color ?? (_hover ? Sys.label : Sys.label2))
                  : Sys.label3),
        ),
      ),
    );
    if (widget.tooltip != null) {
      w = Tooltip(message: widget.tooltip!, child: w);
    }
    return w;
  }
}

/// A status disc: green for ready, orange for working, red for a problem.
class StatusDot extends StatelessWidget {
  final Color color;
  final double size;
  const StatusDot(this.color, {Key? key, this.size = 8}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// A notice inside a plate: an icon in a tinted disc, a title, a line of
/// explanation and an optional action. Used for permissions, updates and
/// install prompts in place of the old gradient banners.
class NoticePlate extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;
  final String? help;
  final VoidCallback? onHelp;
  final VoidCallback? onClose;
  const NoticePlate(
      {Key? key,
      required this.icon,
      required this.tint,
      required this.title,
      required this.body,
      this.action,
      this.onAction,
      this.help,
      this.onHelp,
      this.onClose})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Sys.raised,
        borderRadius: BorderRadius.circular(Sys.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                child: Icon(icon, size: 15, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Sys.label)),
              ),
              if (onClose != null)
                SysIconButton(
                    icon: Icons.close_rounded,
                    size: 22,
                    iconSize: 14,
                    onPressed: onClose),
            ],
          ),
          if (body.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(body,
                  style: TextStyle(
                      fontSize: 12, height: 1.4, color: Sys.label2)),
            ),
          if (action != null || help != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  if (action != null)
                    SizedBox(
                      height: 28,
                      child: ElevatedButton(
                        onPressed: onAction,
                        style: ElevatedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 14)),
                        child: Text(action!),
                      ),
                    ),
                  if (help != null)
                    SizedBox(
                      height: 28,
                      child: TextButton(
                        onPressed: onHelp,
                        child: Text(help!,
                            style: TextStyle(color: Sys.label2)),
                      ),
                    ).marginOnly(left: 4),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
