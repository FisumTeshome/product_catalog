import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline-friendly JSON cache for the latest feed, categories, favorites,
/// recently viewed listings, and post-a-listing autosaved drafts.
class LocalCache {
  static const _feedKey = 'cache_home_feed_v1';
  static const _categoriesKey = 'cache_categories_v1';
  static const _favoritesKey = 'cache_favorites_v1';
  static const _recentlyViewedKey = 'cache_recently_viewed_v1';
  static const _postDraftKey = 'cache_post_listing_draft_v1';

  Future<void> saveJsonList(
    String key,
    List<Map<String, dynamic>> items,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(items));
  }

  Future<List<Map<String, dynamic>>> readJsonList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveFeed(List<Map<String, dynamic>> items) =>
      saveJsonList(_feedKey, items);
  Future<List<Map<String, dynamic>>> readFeed() => readJsonList(_feedKey);

  Future<void> saveCategories(List<Map<String, dynamic>> items) =>
      saveJsonList(_categoriesKey, items);
  Future<List<Map<String, dynamic>>> readCategories() =>
      readJsonList(_categoriesKey);

  Future<void> saveFavorites(List<Map<String, dynamic>> items) =>
      saveJsonList(_favoritesKey, items);
  Future<List<Map<String, dynamic>>> readFavorites() =>
      readJsonList(_favoritesKey);

  Future<void> recordRecentlyViewed(Map<String, dynamic> listingJson) async {
    final existing = await readJsonList(_recentlyViewedKey);
    final id = listingJson['id'];
    final filtered = existing.where((e) => e['id'] != id).toList();
    filtered.insert(0, listingJson);
    if (filtered.length > 15) {
      filtered.removeRange(15, filtered.length);
    }
    await saveJsonList(_recentlyViewedKey, filtered);
  }

  Future<List<Map<String, dynamic>>> readRecentlyViewed() =>
      readJsonList(_recentlyViewedKey);

  Future<void> savePostDraft(Map<String, dynamic> draft) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_postDraftKey, jsonEncode(draft));
  }

  Future<Map<String, dynamic>?> readPostDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_postDraftKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearPostDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_postDraftKey);
  }
}
