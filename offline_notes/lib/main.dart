
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/note_item.dart';
import 'screens/home_screen.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  // Initialize Flutter before using asynchronous platform services.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local storage.
  final prefs = await SharedPreferences.getInstance();

  final storage = StorageService(prefs);

  // Load saved data before runApp().
  final bool savedDarkMode = storage.loadDarkMode();
  final String savedUsername = storage.loadUsername();
  final List<NoteItem> savedNotes = storage.loadNotes();

  runApp(
    NotesApp(
      storage: storage,
      initialDarkMode: savedDarkMode,
      initialUsername: savedUsername,
      initialNotes: savedNotes,
    ),
  );
}

class NotesApp extends StatefulWidget {
  final StorageService storage;
  final bool initialDarkMode;
  final String initialUsername;
  final List<NoteItem> initialNotes;

  const NotesApp({
    super.key,
    required this.storage,
    required this.initialDarkMode,
    required this.initialUsername,
    required this.initialNotes,
  });

  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  late bool isDarkMode;

  @override
  void initState() {
    super.initState();
    isDarkMode = widget.initialDarkMode;
  }

  void changeTheme(bool value) {
    setState(() {
      isDarkMode = value;
    });

    widget.storage.saveDarkMode(value);
  }

  @override
  Widget build(BuildContext context) {
    const Color lightBackground = Color(0xFFF5F0E8);
    const Color darkBackground = Color(0xFF242321);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notes Vault',

      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: lightBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8D735A),
          brightness: Brightness.light,
          surface: lightBackground,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: lightBackground,
          elevation: 0,
          centerTitle: false,
        ),
        cardColor: Colors.white,
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: darkBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB69A7A),
          brightness: Brightness.dark,
          surface: darkBackground,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: darkBackground,
          elevation: 0,
          centerTitle: false,
        ),
      ),

      home: HomeScreen(
        storage: widget.storage,
        initialDarkMode: isDarkMode,
        initialUsername: widget.initialUsername,
        initialNotes: widget.initialNotes,
        onThemeChanged: changeTheme,
      ),
    );
  }
}
