// lib/features/auth/data/models/profile_model.dart

import 'package:isar/isar.dart';

part 'profile_model.g.dart';

@Collection()
class ProfileModel {
  Id id;

  @Index(unique: true, caseSensitive: false)
  String name; // Profil Adı (Örn: Evim, Salon)

  String type; // 'xtream' veya 'm3u'

  String url; // Sunucu URL veya M3U Linki

  String? username; // Sadece Xtream için
  String? password; // Sadece Xtream için

  String? expDate; // Bitiş tarihi

  @Index()
  bool isActivated; // Aktif seçilen profil

  // --- 1. FAVORİLER (Film, Dizi ve Canlı TV) ---
  List<String> favoriteMovieIds;
  List<String> favoriteSeriesIds;
  List<String> favoriteLiveIds;

  // --- 2. CANLI TV İZLEME GEÇMİŞİ ---
  List<String> historyLiveIds;

  // --- 3. İNDİRİLENLER (Sadece Mobil) ---
  List<String> downloadedMovieIds;
  List<String> downloadedSeriesIds;

  // --- 4. İZLEME İLERLEMESİ VE SON İZLENENLER (Film) ---
  List<String> watchMovieIds;
  List<double> watchMovieProgressValues;

  // --- 5. İZLEME İLERLEMESİ VE SON İZLENENLER (Dizi) ---
  List<String> watchSeriesIds; // Bölüm bazlı ilerleme ID'leri
  List<double> watchSeriesProgressValues; // Bölüm bazlı ilerleme değerleri

  List<String> watchParentSeriesIds; // Grid filtrelemesi ve son izlenenler için ana dizi ID'leri
  List<double> watchParentSeriesProgressValues; // Ana dizi ilerleme yüzdeleri
  List<String> watchParentSeriesEpisodeInfos;

  ProfileModel({
    this.id = Isar.autoIncrement,
    this.name = '',
    this.type = '',
    this.url = '',
    this.username,
    this.password,
    this.expDate,
    this.isActivated = false,
    this.favoriteMovieIds = const [],
    this.favoriteSeriesIds = const [],
    this.favoriteLiveIds = const [],
    this.historyLiveIds = const [],
    this.downloadedMovieIds = const [],
    this.downloadedSeriesIds = const [],
    this.watchMovieIds = const [],
    this.watchMovieProgressValues = const [],
    this.watchSeriesIds = const [],
    this.watchSeriesProgressValues = const [],
    this.watchParentSeriesIds = const [],
    this.watchParentSeriesProgressValues = const [],
    this.watchParentSeriesEpisodeInfos = const [],
  });

  ProfileModel copyWith({
    Id? id,
    String? name,
    String? type,
    String? url,
    String? username,
    String? password,
    String? expDate,
    bool? isActivated,
    List<String>? favoriteMovieIds,
    List<String>? favoriteSeriesIds,
    List<String>? favoriteLiveIds,
    List<String>? historyLiveIds,
    List<String>? downloadedMovieIds,
    List<String>? downloadedSeriesIds,
    List<String>? watchMovieIds,
    List<double>? watchMovieProgressValues,
    List<String>? watchSeriesIds,
    List<double>? watchSeriesProgressValues,
    List<String>? watchParentSeriesIds,
    List<double>? watchParentSeriesProgressValues,
    List<String>? watchParentSeriesEpisodeInfos,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      url: url ?? this.url,
      username: username ?? this.username,
      password: password ?? this.password,
      expDate: expDate ?? this.expDate,
      isActivated: isActivated ?? this.isActivated,
      favoriteMovieIds: favoriteMovieIds ?? this.favoriteMovieIds,
      favoriteSeriesIds: favoriteSeriesIds ?? this.favoriteSeriesIds,
      favoriteLiveIds: favoriteLiveIds ?? this.favoriteLiveIds,
      historyLiveIds: historyLiveIds ?? this.historyLiveIds,
      downloadedMovieIds: downloadedMovieIds ?? this.downloadedMovieIds,
      downloadedSeriesIds: downloadedSeriesIds ?? this.downloadedSeriesIds,
      watchMovieIds: watchMovieIds ?? this.watchMovieIds,
      watchMovieProgressValues: watchMovieProgressValues ?? this.watchMovieProgressValues,
      watchSeriesIds: watchSeriesIds ?? this.watchSeriesIds,
      watchSeriesProgressValues: watchSeriesProgressValues ?? this.watchSeriesProgressValues,
      watchParentSeriesIds: watchParentSeriesIds ?? this.watchParentSeriesIds,
      watchParentSeriesProgressValues: watchParentSeriesProgressValues ?? this.watchParentSeriesProgressValues,
      watchParentSeriesEpisodeInfos: watchParentSeriesEpisodeInfos ?? this.watchParentSeriesEpisodeInfos,
    );
  }
}