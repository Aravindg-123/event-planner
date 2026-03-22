import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Glassmorphic chat input bar with neon glow effect.
class GlassInputBar extends StatefulWidget {
  final ValueChanged<String>? onSubmitted;

  const GlassInputBar({super.key, this.onSubmitted});

  @override
  State<GlassInputBar> createState() => _GlassInputBarState();
}

class _GlassInputBarState extends State<GlassInputBar> {
  final TextEditingController _controller = TextEditingController();
  bool _hasFocus = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(_hasFocus ? 0.12 : 0.07),
            Colors.white.withOpacity(0.03),
          ],
        ),
        border: Border.all(
          color: _hasFocus
              ? AppColors.neonBlue.withOpacity(0.7)
              : AppColors.neonBlue.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: _hasFocus
            ? [
                BoxShadow(
                  color: AppColors.neonBlue.withOpacity(0.25),
                  blurRadius: 20,
                  spreadRadius: 1,
                ),
                BoxShadow(
                  color: AppColors.neonPink.withOpacity(0.10),
                  blurRadius: 30,
                  spreadRadius: 0,
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            color: AppColors.neonBlue,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Focus(
              onFocusChange: (hasFocus) => setState(() => _hasFocus = hasFocus),
              child: TextField(
                controller: _controller,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                cursorColor: AppColors.neonBlue,
                cursorWidth: 2,
                decoration: InputDecoration(
                  hintText: 'Ask Aria anything… or type a plan',
                  hintStyle: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onSubmitted: (val) {
                  if (val.trim().isNotEmpty) {
                    widget.onSubmitted?.call(val.trim());
                    _controller.clear();
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              if (_controller.text.trim().isNotEmpty) {
                widget.onSubmitted?.call(_controller.text.trim());
                _controller.clear();
              }
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.neonBlue, AppColors.neonPurple],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.neonBlue.withOpacity(0.4),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
