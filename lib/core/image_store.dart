import 'package:shared_preferences/shared_preferences.dart';

class ImageStore {
  static const String _key = "gallery_images";

  /// SAVE IMAGE PATH
  static Future<void> add(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final images = prefs.getStringList(_key) ?? [];
    images.insert(0, path); // stack-like (latest first)
    await prefs.setStringList(_key, images);
  }

  /// LOAD ALL IMAGES
  static Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  /// DELETE IMAGE
  static Future<void> remove(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final images = prefs.getStringList(_key) ?? [];
    images.remove(path);
    await prefs.setStringList(_key, images);
  }
}
