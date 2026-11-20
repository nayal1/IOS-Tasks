
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note_item.dart';

class StorageService {
  final SharedPreferences prefs;

  StorageService(this.prefs);

  // Storage keys
  static const String themeKey = 'app_theme_dark_mode';
  static const String nameKey = 'user_display_name';
  static const String notesKey = 'saved_notes';

  // Save dark mode setting.
  Future<void> saveDarkMode(bool isDark) async {
    await prefs.setBool(themeKey, isDark);
  }

  // Load dark mode setting.
  bool loadDarkMode() {
    return prefs.getBool(themeKey) ?? false;
  }

  // Save username.
  Future<void> saveUsername(String name) async {
    await prefs.setString(nameKey, name);
  }

  // Load username.
  String loadUsername() {
    return prefs.getString(nameKey) ?? 'Guest User';
  }

  // Save notes as a JSON string.
  Future<void> saveNotes(List<NoteItem> notes) async {
    final List<Map<String, dynamic>> jsonList =
        notes.map((note) => note.toJson()).toList();

    final String jsonString = jsonEncode(jsonList);

    await prefs.setString(notesKey, jsonString);
  }

  // Load notes from JSON.
  List<NoteItem> loadNotes() {
    final String? jsonString = prefs.getString(notesKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decodedData = jsonDecode(jsonString);

      return decodedData.map((item) {
        return NoteItem.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }
}
