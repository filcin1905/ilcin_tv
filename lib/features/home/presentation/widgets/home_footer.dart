import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilcin_tv/core/utils/date_formatter.dart';

import '../../controllers/footer_providers.dart';

class HomeFooter extends ConsumerWidget {
  const HomeFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeProfileAsync = ref.watch(activeProfileProvider);
    final isConnected = ref.watch(internetStatusProvider).value ?? true;

    return activeProfileAsync.when(
      data: (profile) {
        final profileName = profile?.name ?? profile?.username ?? "IPTV";
        final formattedExpDate = DateFormatter.formatExpirationDate(profile?.expDate);

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Sol Taraf: Kutusuz Profil ve Bitiş Tarihi Bilgisi
            Row(
              children: [
                // Profil Bilgisi
                Row(
                  children: [
                    const Icon(Icons.person_outline_rounded, color: Colors.blueAccent, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      "PROFİL: $profileName".toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 14),

                // İnce Dikey Ayraç
                Container(
                  height: 12,
                  width: 1.5,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),

                const SizedBox(width: 14),

                // Bitiş Tarihi Bilgisi
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded, color: Colors.amber, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      "BİTİŞ: $formattedExpDate",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Sağ Taraf: Dinamik İnternet Bağlantı Durumu
            Row(
              children: [
                Icon(
                  isConnected ? Icons.wifi : Icons.wifi_off,
                  color: isConnected ? Colors.greenAccent : Colors.redAccent,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  isConnected ? "İNTERNET BAĞLI" : "BAĞLANTI YOK",
                  style: TextStyle(
                    color: isConnected ? Colors.white70 : Colors.redAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}