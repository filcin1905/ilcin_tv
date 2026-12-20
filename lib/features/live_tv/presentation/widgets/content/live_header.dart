// lib/features/live_tv/presentation/widgets/content/live_header.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilcin_tv/core/providers/media_interaction_provider.dart';
import 'package:ilcin_tv/core/player/domain/media_type.enum.dart';
import 'package:ilcin_tv/core/widgets/app_focus_border.dart';

class LiveHeader extends ConsumerStatefulWidget {
  final String channelId;
  final String selectedItemName; 
  final Color accentColor;
  final bool isTv;

  const LiveHeader({
    super.key,
    required this.channelId,
    required this.selectedItemName,
    required this.accentColor,
    this.isTv = false,
  });

  @override
  ConsumerState<LiveHeader> createState() => _LiveHeaderState();
}

class _LiveHeaderState extends ConsumerState<LiveHeader> {
  late Timer _timer;
  late DateTime _nowTr;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _updateTime();
    });
  }

  void _updateTime() {
    if (mounted) {
      setState(() {
        _nowTr = DateTime.now().toUtc().add(const Duration(hours: 3));
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final interaction = ref.watch(mediaInteractionProvider((widget.channelId, MediaType.live)));

    final months = [
      '', 'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 
      'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'
    ];
    final days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    
    String dayName = days[_nowTr.weekday - 1];
    String monthName = months[_nowTr.month];
    String formattedDate = "${_nowTr.day} $monthName • $dayName";
    String formattedTime = "${_nowTr.hour.toString().padLeft(2, '0')}:${_nowTr.minute.toString().padLeft(2, '0')}";

    return Container(
      height: 48,
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
      decoration: BoxDecoration(
        color: const Color(0xFF151922).withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Sol Taraf: Seçilen İndikatör Noktası ve Aktif Kanal Adı
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: widget.accentColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.selectedItemName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          // Sağ Taraf: Favori, Kaydet ve İkonlarla Birebir Aynı Yükseklikte Tarih/Saat Kutusu
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Favori Butonu (Kalp) - Aktifken Kırmızı
              _HeaderActionButton(
                icon: interaction.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                iconColor: interaction.isFavorite ? const Color(0xFFEF4444) : Colors.white.withValues(alpha: 0.85),
                accentColor: widget.accentColor,
                onTap: () {
                  ref.read(mediaInteractionProvider((widget.channelId, MediaType.live)).notifier).toggleFavorite();
                },
              ),
              const SizedBox(width: 4),

          
              // 3. Tarih ve Saat Kutusu (İkonlarla aynı 32px yükseklik)
              Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formattedDate,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 1,
                      height: 12,
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formattedTime,
                      style: TextStyle(
                        color: widget.accentColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// TV kumandası odaklanma uyumlu header buton bileşeni
class _HeaderActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color accentColor;
  final VoidCallback onTap;

  const _HeaderActionButton({
    required this.icon,
    required this.iconColor,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppFocusBorder(
      onTap: onTap,
      focusedBorderColor: accentColor,
      borderRadius: 8,
      child: Container(
        padding: const EdgeInsets.all(6.0),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: 20,
        ),
      ),
    );
  }
}