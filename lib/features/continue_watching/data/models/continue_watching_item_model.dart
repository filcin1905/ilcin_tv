// lib/features/continue_watching/data/models/continue_watching_item_model.dart

import 'package:isar/isar.dart';

part 'continue_watching_item_model.g.dart';

@Collection()
class ContinueWatchingItemModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, caseSensitive: false)
  String mediaId; // Dizi için parentSeriesId (tekilleştirme için), Film için movie_id

  String profileId; // Hangi profile ait olduğu

  String title; // Film veya Dizi adı
  String posterUrl;
  String? localPosterPath;

  String mediaType; // 'movie' veya 'series'
  String? quality;
  String? duration; // Toplam süre (örn: "01:45:00")
  
  String? episodeId; // Oynatıcının doğrudan başlatılabilmesi için son bölümün ID'si
  int? seasonNumber;
  int? episodeNumber;
  String? episodeTitle; // Bölüm adı (Diziler için)

  List<String> watchedEpisodeIds; // <--- YENİ: Bu diziye ait bugüne kadar izlenen tüm bölümlerin ID'leri burada birikecek

  double progress; // 0.0 ile 1.0 arası izleme yüzdesi
  int lastPositionSeconds; // Kaldığı saniye

  @Index()
  DateTime? updatedAt; // Son güncellenme / izlenme tarihi

  ContinueWatchingItemModel({
    this.mediaId = '',
    this.profileId = '',
    this.title = '',
    this.posterUrl = '',
    this.localPosterPath,
    this.mediaType = 'movie',
    this.quality,
    this.duration,
    this.episodeId,
    this.seasonNumber,
    this.episodeNumber,
    this.episodeTitle,
    this.watchedEpisodeIds = const [],
    this.progress = 0.0,
    this.lastPositionSeconds = 0,
    this.updatedAt,
  });
}