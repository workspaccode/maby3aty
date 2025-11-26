import 'package:fluent_ui/fluent_ui.dart';
import 'package:window_manager/window_manager.dart';

/// Modern Custom Title Bar for Windows
class ModernTitleBar extends StatelessWidget {
  final String title;
  final Widget? leading;
  final List<Widget>? actions;

  const ModernTitleBar({
    super.key,
    required this.title,
    this.leading,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = FluentTheme.of(context).brightness == Brightness.dark;

    return Container(
      height: 48,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF2D2D2D), const Color(0xFF1F1F1F)]
              : [Colors.white, const Color(0xFFF8F8F8)],
        ),
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.black.withOpacity(0.05),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Drag area for moving window
          Expanded(
            child: DragToMoveArea(
              child: Row(
                children: [
                  if (leading != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 8),
                      child: leading,
                    ),
                  ] else
                    const SizedBox(width: 16),

                  // App Icon
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF60CDFF), const Color(0xFF00C7D4)]
                            : [
                                const Color(0xFF0078D4),
                                const Color(0xFF00B7C3),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      FluentIcons.health,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Title
                  Text(
                    title,
                    style: FluentTheme.of(context).typography.body?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),

                  const Spacer(),

                  // Custom actions
                  if (actions != null) ...actions!,
                ],
              ),
            ),
          ),

          // Window controls
          _WindowButtons(isDark: isDark),
        ],
      ),
    );
  }
}

class _WindowButtons extends StatelessWidget {
  final bool isDark;

  const _WindowButtons({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _WindowButton(
          icon: FluentIcons.chrome_minimize,
          onPressed: () => windowManager.minimize(),
          isDark: isDark,
        ),
        _WindowButton(
          icon: FluentIcons.checkbox_composite,
          onPressed: () async {
            if (await windowManager.isMaximized()) {
              windowManager.unmaximize();
            } else {
              windowManager.maximize();
            }
          },
          isDark: isDark,
        ),
        _WindowButton(
          icon: FluentIcons.chrome_close,
          onPressed: () => windowManager.close(),
          isClose: true,
          isDark: isDark,
        ),
      ],
    );
  }
}

class _WindowButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isClose;
  final bool isDark;

  const _WindowButton({
    required this.icon,
    required this.onPressed,
    this.isClose = false,
    required this.isDark,
  });

  @override
  State<_WindowButton> createState() => _WindowButtonState();
}

class _WindowButtonState extends State<_WindowButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: Container(
          width: 46,
          height: 48,
          decoration: BoxDecoration(
            color: _isHovering
                ? (widget.isClose
                      ? const Color(0xFFE81123)
                      : (widget.isDark
                            ? Colors.white.withOpacity(0.1)
                            : Colors.black.withOpacity(0.05)))
                : Colors.transparent,
          ),
          child: Icon(
            widget.icon,
            size: 10,
            color: _isHovering && widget.isClose
                ? Colors.white
                : (widget.isDark ? Colors.white : Colors.black),
          ),
        ),
      ),
    );
  }
}
