import 'package:ilcin_tv/core/network/api_client.dart';
import 'package:ilcin_tv/features/auth/data/models/profile_model.dart';
import '../datasources/live_local_datasource.dart';
import '../models/channel_model.dart';
import '../models/category_model.dart';

class LiveRepository {
  final LiveLocalDataSource _localDataSource = LiveLocalDataSource();
  final ApiClient _apiClient = ApiClient();

  Future<ProfileModel?> fetchActiveProfile() async {
    return await _localDataSource.getActiveProfile();
  }

  Future<List<ChannelModel>> fetchChannels(String profileId) async {
    final rawData = await _localDataSource.getCachedData(profileId, ['live_streams', 'live_channels']);
    return rawData.map((json) => ChannelModel.fromJson(json)).toList();
  }

  Future<List<CategoryModel>> fetchCategories(String profileId) async {
    final rawData = await _localDataSource.getCachedData(profileId, ['live_categories']);
    return rawData.map((json) => CategoryModel.fromJson(json)).toList();
  }

  Future<dynamic> fetchEpgData(String profileId) async {
    return await _localDataSource.getEpgData(profileId);
  }

  // Tipi List<Map<String, dynamic>> dönecek şekilde Map'liyoruz
  Future<List<Map<String, dynamic>>> fetchShortEpgFromApi({
    required String serverUrl,
    required String username,
    required String password,
    required String streamId,
  }) async {
    try {
      final response = await _apiClient.fetchShortEpg(
        serverUrl: serverUrl,
        username: username,
        password: password,
        streamId: streamId,
      );
      
      // List<dynamic>'i List<Map<String, dynamic>> tipine güvenli bir şekilde dönüştürüyoruz
      return response.map((item) => Map<String, dynamic>.from(item as Map)).toList();
    } catch (_) {
      return [];
    }
  }
}