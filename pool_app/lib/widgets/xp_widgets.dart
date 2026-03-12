import 'package:flutter/material.dart';
import '../theme/retro_theme.dart';

/// XP-style window frame with title bar, used as a dialog/page wrapper
class XpWindow extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? titleBarActions;
  final VoidCallback? onClose;

  const XpWindow({
    super.key,
    required this.title,
    required this.child,
    this.titleBarActions,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: RetroTheme.raisedBox(color: const Color(0xFFECE9D8)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title bar
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0A246A),
                  Color(0xFF3A6EA5),
                  Color(0xFF0A246A),
                ],
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.window, size: 14, color: Colors.white),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Courier',
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (titleBarActions != null) ...titleBarActions!,
                if (onClose != null) ...[
                  const SizedBox(width: 4),
                  _TitleBarButton(
                    label: 'X',
                    color: const Color(0xFFCC3333),
                    onTap: onClose!,
                  ),
                ],
              ],
            ),
          ),
          // Content
          child,
        ],
      ),
    );
  }
}

class _TitleBarButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _TitleBarButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 20,
        height: 20,
        decoration: RetroTheme.raisedBox(color: color),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

/// Classic XP raised button
class XpButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final double? width;
  final bool compact;

  const XpButton({
    super.key,
    required this.label,
    this.icon,
    required this.onTap,
    this.width,
    this.compact = false,
  });

  @override
  State<XpButton> createState() => _XpButtonState();
}

class _XpButtonState extends State<XpButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: Container(
        width: widget.width,
        decoration: _pressed
            ? RetroTheme.sunkenBox(color: const Color(0xFFCCC8BC))
            : RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? 8 : 16,
          vertical: widget.compact ? 4 : 8,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, size: 14, color: Colors.black87),
              SizedBox(width: widget.compact ? 4 : 8),
            ],
            Text(
              widget.label,
              style: const TextStyle(
                fontFamily: 'Courier',
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// XP-style text input field
class XpTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? hintText;
  final String? label;

  const XpTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              label!,
              style: const TextStyle(
                fontFamily: 'Courier',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        Container(
          decoration: RetroTheme.sunkenBox(color: Colors.white),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: TextField(
            controller: controller,
            style: const TextStyle(
              fontFamily: 'Courier',
              fontSize: 13,
              color: Colors.black,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hintText,
              hintStyle: TextStyle(
                fontFamily: 'Courier',
                fontSize: 13,
                color: Colors.grey.shade500,
              ),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 6),
            ),
          ),
        ),
      ],
    );
  }
}

/// XP-style message box / dialog
Future<bool?> showXpDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'OK',
  String? cancelLabel,
  IconData icon = Icons.info_outline,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => Center(
      child: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 340,
          child: XpWindow(
            title: title,
            onClose: () => Navigator.pop(ctx, false),
            child: Container(
              color: const Color(0xFFECE9D8),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, size: 32, color: const Color(0xFF0A246A)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          message,
                          style: const TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      XpButton(
                        label: confirmLabel,
                        onTap: () => Navigator.pop(ctx, true),
                        compact: true,
                      ),
                      if (cancelLabel != null) ...[
                        const SizedBox(width: 8),
                        XpButton(
                          label: cancelLabel,
                          onTap: () => Navigator.pop(ctx, false),
                          compact: true,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
