// lib/features/auth/widgets/profile_card.dart

import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';

class ProfileCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color backgroundColor;
  final bool isBordered;
  final bool isEditMode;
  final bool autoFocusEdit;
  final bool enabled;
  final VoidCallback? onTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;

  const ProfileCard({
    super.key,
    required this.title,
    required this.icon,
    required this.backgroundColor,
    this.isBordered = false,
    this.isEditMode = false,
    this.autoFocusEdit = false,
    this.enabled = true,
    this.onTap,
    this.onEditTap,
    this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Düzenleme modunda üstteki butonlar için yüksekliği dinamik artırıyoruz
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 130,
          height: isEditMode ? 130 + 45 : 130,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Düzenle ve Sil Butonları (Artık tam layout sınırları içinde ve tıklanabilir)
              if (isEditMode)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _IconButton(
                        icon: Icons.edit_rounded,
                        color: Colors.blueAccent,
                        onTap: onEditTap,
                        autofocus: autoFocusEdit,
                      ),
                      const SizedBox(width: 12),
                      _IconButton(
                        icon: Icons.delete_rounded,
                        color: Colors.redAccent,
                        onTap: onDeleteTap,
                        autofocus: false,
                      ),
                    ],
                  ),
                ),

              // Kartın kendisi (Düzen modunda 45px aşağı kaydırılır)
              Positioned(
                top: isEditMode ? 45 : 0,
                left: 0,
                right: 0,
                height: 130,
                child: !isEditMode
                    ? AppFocusBorder(
                        borderRadius: BorderRadius.circular(22),
                        enableScale: true,
                        focusedBorderWidth: 3,
                        onTap: enabled ? onTap : null,
                        child: Container(
                          decoration: BoxDecoration(
                            color: backgroundColor,
                            borderRadius: BorderRadius.circular(18),
                            border: isBordered
                                ? Border.all(color: Colors.white24, width: 1.5)
                                : null,
                          ),
                          child: Icon(
                            icon,
                            size: 56,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : Container(
                        decoration: BoxDecoration(
                          color: backgroundColor.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.white24, width: 1.5),
                        ),
                        child: Icon(
                          icon,
                          size: 56,
                          color: Colors.white60,
                        ),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final bool autofocus;

  const _IconButton({
    required this.icon,
    required this.color,
    this.onTap,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppFocusBorder(
      autofocus: autofocus,
      borderRadius: BorderRadius.circular(30),
      onTap: onTap,
      child: Builder(
        builder: (context) {
          final isFocused = Focus.of(context).hasFocus;
          return AnimatedScale(
            scale: isFocused ? 1.15 : 1.0,
            duration: const Duration(milliseconds: 150),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isFocused ? color : Colors.black87,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isFocused ? Colors.white : color,
                  width: 2.5,
                ),
                boxShadow: isFocused
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.5),
                          blurRadius: 10,
                          spreadRadius: 2,
                        )
                      ]
                    : [],
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
          );
        },
      ),
    );
  }
}