import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/category/category_settings_modal.dart'; 

enum SectionType { liveTv, movies, series }

class ViewSettingsService {

  static String _buildKey(String profileId, SectionType section, String key) {
    return 'profile_${profileId}_${section.name}_$key';
  }

  /// Seçili profil ve bölüm için ayarları cihaz hafızasından okur
  static Future<({bool showTitles, SortOption sortOption})> loadSettings({
    required String profileId,
    required SectionType section,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final showTitlesKey = _buildKey(profileId, section, 'show_titles');
    final sortOptionKey = _buildKey(profileId, section, 'sort_option');

    final showTitles = prefs.getBool(showTitlesKey) ?? true;
    final sortIndex = prefs.getInt(sortOptionKey) ?? SortOption.defaultOrder.index;

    // Index sınır dışındaysa güvenli şekilde varsayılana döner
    final sortOption = (sortIndex >= 0 && sortIndex < SortOption.values.length)
        ? SortOption.values[sortIndex]
        : SortOption.defaultOrder;

    return (showTitles: showTitles, sortOption: sortOption);
  }

  /// Seçili profil ve bölüm için ayarları cihaza kaydeder
  static Future<void> saveSettings({
    required String profileId,
    required SectionType section,
    required bool showTitles,
    required SortOption sortOption,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final showTitlesKey = _buildKey(profileId, section, 'show_titles');
    final sortOptionKey = _buildKey(profileId, section, 'sort_option');

    await prefs.setBool(showTitlesKey, showTitles);
    await prefs.setInt(sortOptionKey, sortOption.index);
  }
}