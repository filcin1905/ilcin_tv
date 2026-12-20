// lib/features/downloads/data/models/download_item_model.dart

import 'package:isar/isar.dart';

part 'download_item_model.g.dart';

@Collection()
class DownloadItemModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String mediaId;
  
  late String profileId;
  late String title;
  late String posterUrl;
  late String localPath;
  
  String? localPosterPath; // Yerel poster yolu (İnternetsiz mod için)

  // --- KART VE İÇERİK BİLGİLERİ ---
  late String mediaType;       // 'movie' veya 'series'
  String? duration;            // Süre (Örn: "125 dk")
  String? quality;             // Çözünürlük (Örn: "1080p")
  String? fileSize;            // Dosya boyutu (Örn: "1.2 GB")
  
  // Diziler için ekstra alanlar
  int? seasonNumber;           
  int? episodeNumber;
  String? episodeTitle;        // Bölüm adı
  // ----------------------------------

  double progress = 0.0;
  bool isCompleted = false;
  DateTime? downloadedAt;
}