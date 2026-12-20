// app_router.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/splash/presentation/splash_screen.dart';
import '../../features/auth/presentation/screens/add_profile_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/auth/presentation/screens/profiles_screen.dart';
import '../../features/auth/data/models/profile_model.dart';
import '../player/domain/media_type.enum.dart';
// Kategori ve Detay Ekranları
import '../../features/live_tv/presentation/screens/live_categories_screen.dart';
import '../../features/movies/presentation/screens/movies_categories_screen.dart';
import '../../features/series/presentation/screens/series_categories_screen.dart';
import '../../features/live_tv/presentation/screens/live_detail_screen.dart';
import '../../features/movies/presentation/screens/movie_detail_screen.dart';
import '../../features/series/presentation/screens/series_detail_screen.dart';
import '../../features/downloads/presentation/screens/downloads_screen.dart';
import '../../features/continue_watching/presentation/screens/continue_watching_screen.dart';
import '../../features/favorites/presentation/screens/favorites_screen.dart';
import '../player/overlay/media_play_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/add-profile',
      builder: (context, state) {
        final profile = state.extra as ProfileModel?;
        return AddProfileScreen(profile: profile);
      },
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/profiles',
      builder: (context, state) => const ProfilesScreen(),
    ),
    // Canlı TV Kategorileri
    GoRoute(
      path: '/live-categories',
      builder: (context, state) => const LiveCategoriesScreen(),
    ),
    // Film Kategorileri
    GoRoute(
      path: '/movies-categories',
      builder: (context, state) => const MoviesCategoriesScreen(),
    ),
    // Dizi Kategorileri
    GoRoute(
      path: '/series-categories',
      builder: (context, state) => const SeriesCategoriesScreen(),
    ),
    GoRoute(
      path: '/downloads',
      builder: (context, state) => const DownloadsScreen(),
    ),
    GoRoute(
      path: '/continue_watching',
      builder: (context, state) => const ContinueWatchingScreen(),
    ),
    GoRoute(
      path: '/favorites',
      builder: (context, state) => const FavoritesScreen(),
    ),
    // Canlı TV Detay Ekranı
    GoRoute(
      path: '/live-detail',
      builder: (context, state) {
        final rawExtra = state.extra;

        Map<String, dynamic> extraData = {};

        if (rawExtra is Map<String, dynamic>) {
          extraData = rawExtra;
        } else if (rawExtra is Map) {
          extraData = Map<String, dynamic>.from(rawExtra);
        } else if (rawExtra != null) {
          extraData = {'channel': rawExtra};
        }

        final accentColor = extraData['accentColor'] as Color;
        return LiveDetailScreen(
          initialChannel: extraData,
          accentColor: accentColor,
        );
      },
    ),
    // Film Detay Ekranı
    GoRoute(
      path: '/movies-detail',
      builder: (context, state) {
        final rawExtra = state.extra;

        Map<String, dynamic> extraData = {};

        if (rawExtra is Map<String, dynamic>) {
          extraData = rawExtra;
        } else if (rawExtra is Map) {
          extraData = Map<String, dynamic>.from(rawExtra);
        }

        final movieMap = extraData['movie'] is Map
            ? Map<String, dynamic>.from(extraData['movie'] as Map)
            : extraData;

        final accentColor = extraData['accentColor'] as Color;

        return MovieDetailScreen(
          movie: movieMap,
          accentColor: accentColor,
        );
      },
    ),
    GoRoute(
      path: '/series-detail',
      builder: (context, state) {
        final rawExtra = state.extra;

        Map<String, dynamic> extraData = {};

        if (rawExtra is Map<String, dynamic>) {
          extraData = rawExtra;
        } else if (rawExtra is Map) {
          extraData = Map<String, dynamic>.from(rawExtra);
        }

        // Film detayındaki yapı ile tam uyumlu (İster doğrudan map verilsin ister 'series' anahtarı ile)
        final seriesMap = extraData['series'] is Map
            ? Map<String, dynamic>.from(extraData['series'] as Map)
            : extraData;

        final accentColor = extraData['accentColor'] as Color? ?? Colors.orange;

        return SeriesDetailScreen(
          series: seriesMap,
          accentColor: accentColor,
        );
      },
    ),

    // Ortak Oynatıcı Ekranı (Canlı TV, Film ve Diziler için tek rota)
    GoRoute(
      path: '/player',
      builder: (context, state) {
        final rawExtra = state.extra;
        Map<String, dynamic> extraData = {};

        if (rawExtra is Map<String, dynamic>) {
          extraData = rawExtra;
        } else if (rawExtra is Map) {
          extraData = Map<String, dynamic>.from(rawExtra);
        }

        final videoUrl = extraData['videoUrl'] as String? ?? '';
        final title = extraData['title'] ?? '';
        final mediaId = extraData['mediaId'] as String? ?? '';
        final seriesId = extraData['seriesId'] as String? ?? ''; 
        
        // Sezon ve Bölüm Numaraları
        final seasonNumber = extraData['seasonNumber'] as int?;
        final episodeNumber = extraData['episodeNumber'] as int?;

        // --- EKLENDİ: Poster ve Detay Parametreleri ---
        final posterUrl = extraData['posterUrl'] as String? ?? '';
        final localPosterPath = extraData['localPosterPath'] as String?;
        final quality = extraData['quality'] as String?;
        final duration = extraData['duration'] as String?;

        final accentColor = extraData['accentColor'] as Color? ?? Colors.blue;

        // --- KATI MEDYA TİPİ KONTROLÜ (Varsayılan Yok!) ---
        final rawMediaType = extraData['mediaType'];
        
        assert(rawMediaType != null, 'HATA: /player rotasına giderken mediaType parametresi ZORUNLUDUR!');

        MediaType mediaType;

        if (rawMediaType is MediaType) {
          mediaType = rawMediaType;
        } else if (rawMediaType is String) {
          switch (rawMediaType.toLowerCase()) {
            case 'live':
              mediaType = MediaType.live;
              break;
            case 'series':
              mediaType = MediaType.series;
              break;
            case 'movie':
              mediaType = MediaType.movie;
              break;
            default:
              throw ArgumentError('Geçersiz mediaType değeri: $rawMediaType');
          }
        } else {
          throw ArgumentError('mediaType parametresi desteklenmeyen bir tipte!');
        }

        return MediaPlayScreen(
          videoUrl: videoUrl,
          title: title,
          posterUrl: posterUrl,             // <-- Zorunlu parametre eklendi
          localPosterPath: localPosterPath, // <-- Eklendi
          quality: quality,                 // <-- Eklendi
          duration: duration,               // <-- Eklendi
          mediaType: mediaType, 
          mediaId: mediaId,
          seriesId: seriesId.isNotEmpty ? seriesId : null,
          seasonNumber: seasonNumber,   
          episodeNumber: episodeNumber, 
          accentColor: accentColor,
        );
      },
    ),
  ],
);
