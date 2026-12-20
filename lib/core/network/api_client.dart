import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

class ApiClient {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 60),
      headers: {
        'User-Agent': 'IPTVSmartersPro/1.0.0',
        'Accept': '*/*',
      },
    ),
  );

  /// Büyük JSON verilerini TV işlemcisini ve ana thread'i dondurmadan arka planda çözer
  Future<dynamic> _parseData(dynamic rawData) async {
    if (rawData == null) return null;
    if (rawData is String) {
      try {
        // Büyük listelerde UI donmalarını (ANR) önlemek için compute kullanıyoruz
        return await compute(jsonDecode, rawData);
      } catch (_) {
        return rawData;
      }
    }
    return rawData;
  }

  /// Tek bir isteğin patlaması diğer istekleri bozmasın diye güvenli sarmalayıcı
  Future<dynamic> _safeGet(String url) async {
    try {
      final response = await _dio.get(url);
      return await _parseData(response.data);
    } catch (e) {
      debugPrint('İstek hatası ($url): $e');
      return null;
    }
  }

  /// 1. Giriş anında kullanıcı doğrulama
  Future<Map<String, dynamic>?> fetchUserInfo({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    final formattedUrl = serverUrl.endsWith('/')
        ? serverUrl.substring(0, serverUrl.length - 1)
        : serverUrl;

    final url = '$formattedUrl/player_api.php?username=$username&password=$password';
    final result = await _safeGet(url);

    if (result is Map) {
      return Map<String, dynamic>.from(result);
    }
    return null;
  }

  /// Canlı yayın listesini çeker
  Future<List<dynamic>> fetchLiveStreams({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    final formattedUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final url = '$formattedUrl/player_api.php?username=$username&password=$password&action=get_live_streams';
    final result = await _safeGet(url);
    return result is List ? result : [];
  }

  /// Film (VOD) listesini çeker
  Future<List<dynamic>> fetchVodStreams({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    final formattedUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final url = '$formattedUrl/player_api.php?username=$username&password=$password&action=get_vod_streams';
    final result = await _safeGet(url);
    return result is List ? result : [];
  }

  /// Dizi listesini çeker
  Future<List<dynamic>> fetchSeries({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    final formattedUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final url = '$formattedUrl/player_api.php?username=$username&password=$password&action=get_series';
    final result = await _safeGet(url);
    return result is List ? result : [];
  }

  /// Belirli bir filmin (VOD) detaylı bilgilerini çeker (Yönetmen, oyuncular, özet vb.)
  Future<Map<String, dynamic>?> fetchVodInfo({
    required String serverUrl,
    required String username,
    required String password,
    required dynamic vodId,
  }) async {
    final formattedUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final url = '$formattedUrl/player_api.php?username=$username&password=$password&action=get_vod_info&vod_id=$vodId';
    final result = await _safeGet(url);
    if (result is Map) {
      return Map<String, dynamic>.from(result);
    }
    return null;
  }

  /// Belirli bir dizinin detaylı bilgilerini ve sezon/bölüm listesini çeker
  Future<Map<String, dynamic>?> fetchSeriesInfo({
    required String serverUrl,
    required String username,
    required String password,
    required dynamic seriesId,
  }) async {
    final formattedUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final url = '$formattedUrl/player_api.php?username=$username&password=$password&action=get_series_info&series_id=$seriesId';
    final result = await _safeGet(url);
    if (result is Map) {
      return Map<String, dynamic>.from(result);
    }
    return null;
  }

  /// Tüm kanalların EPG verilerini çeker
  Future<dynamic> fetchAllEpg({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    final formattedUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final url = '$formattedUrl/player_api.php?username=$username&password=$password&action=get_simple_table_response';
    final result = await _safeGet(url);
    return result;
  }

  /// Belirli bir kanal için kısa EPG verisini çeker
  Future<List<dynamic>> fetchShortEpg({
    required String serverUrl,
    required String username,
    required String password,
    required String streamId,
  }) async {
    final formattedUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final url = '$formattedUrl/player_api.php?username=$username&password=$password&action=get_short_epg&stream_id=$streamId';
    final result = await _safeGet(url);
    
    if (result is Map) {
      if (result['epg_listings'] is List) {
        return result['epg_listings'];
      }
    } else if (result is List) {
      return result;
    }
    return [];
  }

  /// 2. Ana sayfada veri yükleme (TV bellek sınırlarını korumak için kademeli/güvenli yapı)
  Future<Map<String, dynamic>> fetchAllXtreamData({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    final formattedUrl = serverUrl.endsWith('/')
        ? serverUrl.substring(0, serverUrl.length - 1)
        : serverUrl;

    final baseUrl = '$formattedUrl/player_api.php?username=$username&password=$password';

    // Önce kritik ve hafif verileri çek (Auth ve Kategoriler)
    final userInfo = await _safeGet(baseUrl);
    final liveCat = await _safeGet('$baseUrl&action=get_live_categories');
    final vodCat = await _safeGet('$baseUrl&action=get_vod_categories');
    final seriesCat = await _safeGet('$baseUrl&action=get_series_categories');

    // Ağır listeleri (Streams ve EPG) arka arkaya veya kontrollü çekerek RAM çökmesini önle
    final liveStreams = await _safeGet('$baseUrl&action=get_live_streams');
    final vodStreams = await _safeGet('$baseUrl&action=get_vod_streams');
    final seriesList = await _safeGet('$baseUrl&action=get_series');
    
    // EPG genelde en büyük dosyadır, isteğe bağlı veya en son yüklenmelidir
    dynamic epgResult = await _safeGet('$baseUrl&action=get_simple_table_response');
    
    if (epgResult is Map && (epgResult.containsKey('user_info') || !epgResult.containsKey('epg_listings'))) {
      epgResult = null; 
    }

    return {
      'user_info': userInfo is Map ? userInfo : {},
      'live_categories': liveCat is List ? liveCat : [],
      'vod_categories': vodCat is List ? vodCat : [],
      'series_categories': seriesCat is List ? seriesCat : [],
      'live_streams': liveStreams is List ? liveStreams : [],
      'vod_streams': vodStreams is List ? vodStreams : [],
      'series_list': seriesList is List ? seriesList : [],
      'live_epg': epgResult,
    };
  }
}