import 'package:flutter/material.dart';
import 'package:ilcin_tv/core/utils/date_formatter.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';
import '../widgets/power_off_dialog.dart';

class HomeHeader extends StatelessWidget {
  final bool isSyncing;
  final VoidCallback? onRefresh;
  final VoidCallback? onProfileTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onLogoutTap;

  const HomeHeader({
    super.key,
    this.isSyncing = false,
    this.onRefresh,
    this.onProfileTap,
    this.onSettingsTap,
    this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    // Tüm standart ikonlarda ortak kullanılacak şık mat beyaz tonu
    const Color headerIconColor = Color(0xFFE0E6ED);

    return SizedBox(
      height: 50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Sol: Logo
          Image.asset(
            'assets/logo.png',
            height: 48,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Text(
                'İLÇİN TV',
                style: TextStyle(
                  color: Color(0xFF2F80ED),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              );
            },
          ),

          // Orta: Büyütülmüş ve Dikey Hizalanmış Saat & Tarih
          _buildTimeWidget(),

          // Sağ: Tek Renk Mat Beyaz İkonlar ve Kırmızı Kapatma Butonu
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildActionIcon(
                isSyncing ? Icons.sync_disabled : Icons.sync,
                onRefresh,
                color: headerIconColor,
                isLoading: isSyncing,
              ),
              const SizedBox(width: 4),

              _buildActionIcon(
                Icons.manage_accounts_rounded,
                onProfileTap,
                color: headerIconColor,
              ),
              const SizedBox(width: 4),

              _buildActionIcon(
                Icons.settings_outlined,
                onSettingsTap,
                color: headerIconColor,
              ),
              const SizedBox(width: 4),

              _buildActionIcon(
                Icons.power_settings_new_rounded,
                () {
                  if (onLogoutTap != null) {
                    onLogoutTap!();
                  } else {
                    PowerOffDialog.show(context);
                  }
                },
                color: Colors.redAccent,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Büyütülmüş Saat ve Dengelenmiş Dikey Ayraçlı Tarih Alanı
  Widget _buildTimeWidget() {
    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, snapshot) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Büyütülmüş Saat
            Text(
              DateFormatter.formatCurrentTime(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
                height: 1.0,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 12),

            // Uzatılmış Dikey Ayraç
            Container(
              height: 24,
              width: 2,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            const SizedBox(width: 12),

            // Dikey Yüksekliğe Tam Oturan Gün ve Tarih Alanı
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormatter.getTurkishDay().toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  DateFormatter.formatCurrentDate(),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.5,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// Kutusuz İkon Buton Yapısı
  Widget _buildActionIcon(
    IconData icon,
    VoidCallback? onTap, {
    required Color color,
    bool isLoading = false,
  }) {
    return AppFocusBorder(
      onTap: isLoading ? null : onTap,
      activeColor: color,
      borderRadius: 8,
      padding: const EdgeInsets.all(6),
      child: SizedBox(
        width: 30,
        height: 30,
        child: Center(
          child: isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: color,
                  ),
                )
              : Icon(
                  icon,
                  color: color,
                  size: 26,
                ),
        ),
      ),
    );
  }
}