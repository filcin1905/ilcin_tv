// add_profile_sidebar.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ilcin_tv/core/utils/device_service.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';

class AddProfileSidebar extends StatelessWidget {
  final bool isEditing;
  final bool isKeyboardOpen;

  const AddProfileSidebar({
    super.key,
    required this.isEditing,
    required this.isKeyboardOpen,
  });

  @override
  Widget build(BuildContext context) {
    final canGoBack = context.canPop();

    return Container(
      width: MediaQuery.of(context).size.width * 0.32,
      color: const Color(0xFF1B1E28),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Stack(
        children: [
          // Logo Sidebar'ın Tam Merkezinde (Dead-center)
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: isKeyboardOpen ? 45 : 90,
              child: Image.asset(
                'assets/logo.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.tv_rounded,
                    size: isKeyboardOpen ? 40 : 70,
                    color: const Color(0xFF3B82F6),
                  );
                },
              ),
            ),
          ),

          // Geri Tuşu ve Başlık En Üstte Sol Hizalı
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Row(
              children: [
                if (canGoBack)
                  AppFocusBorder(
                    autofocus: DeviceService.isTV,
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => context.pop(),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                if (canGoBack) const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isEditing ? 'PROFİLİ GÜNCELLE' : 'YENİ PROFİL EKLE',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}