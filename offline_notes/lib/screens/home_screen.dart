
import 'package:flutter/material.dart';

import '../models/note_item.dart';
import '../services/storage_service.dart';

class HomeScreen extends StatefulWidget {
  final StorageService storage;
  final bool initialDarkMode;
  final String initialUsername;
  final List<NoteItem> initialNotes;
  final ValueChanged<bool> onThemeChanged;

  const HomeScreen({
    super.key,
    required this.storage,
    required this.initialDarkMode,
    required this.initialUsername,
    required this.initialNotes,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late String username;
  late List<NoteItem> notes;

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController noteController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    username = widget.initialUsername;
    notes = List.from(widget.initialNotes);

    nameController.text =
        username == 'Guest User' ? '' : username;
  }

  @override
  void dispose() {
    nameController.dispose();
    noteController.dispose();
    super.dispose();
  }

  // Save username.
  Future<void> saveUsername() async {
    final String newName = nameController.text.trim();

    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your name.'),
        ),
      );
      return;
    }

    await widget.storage.saveUsername(newName);

    setState(() {
      username = newName;
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Username saved successfully!'),
      ),
    );
  }

  // Add a new note.
  Future<void> addNote() async {
    final String title = noteController.text.trim();

    if (title.isEmpty) {
      return;
    }

    final DateTime now = DateTime.now();

    final String dateText =
        '${now.day.toString().padLeft(2, '0')}.'
        '${now.month.toString().padLeft(2, '0')}.'
        '${now.year}';

    final newNote = NoteItem(
      id: now.microsecondsSinceEpoch,
      title: title,
      dateText: dateText,
      isCompleted: false,
    );

    setState(() {
      notes.insert(0, newNote);
      noteController.clear();
    });

    await widget.storage.saveNotes(notes);
  }

  // Toggle note completion.
  Future<void> toggleNote(int id) async {
    setState(() {
      notes = notes.map((note) {
        if (note.id == id) {
          return note.copyWith(
            isCompleted: !note.isCompleted,
          );
        }

        return note;
      }).toList();
    });

    await widget.storage.saveNotes(notes);
  }

  // Delete a note.
  Future<void> deleteNote(int id) async {
    setState(() {
      notes.removeWhere((note) => note.id == id);
    });

    await widget.storage.saveNotes(notes);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Note deleted.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = widget.initialDarkMode;

    final Color secondaryText =
        Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notes Vault',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Your data is saved locally.'),
                ),
              );
            },
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [

            // USER PROFILE
            Text(
              'Hello, $username!',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            const SizedBox(height: 6),

            Text(
              'Your personal space for notes and ideas.',
              style: TextStyle(color: secondaryText),
            ),

            const SizedBox(height: 24),

            // THEME SETTINGS
            _buildSectionTitle(context, 'Appearance'),

            Card(
              child: SwitchListTile(
                secondary: Icon(
                  isDark ? Icons.dark_mode : Icons.light_mode,
                ),
                title: const Text(
                  'Dark Mode',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Save your preferred theme',
                ),
                value: isDark,
                onChanged: widget.onThemeChanged,
              ),
            ),

            const SizedBox(height: 24),

            // PROFILE SETTINGS
            _buildSectionTitle(context, 'User Profile'),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: nameController,
                      textCapitalization:
                          TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Your username',
                        hintText: 'Enter your name',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: saveUsername,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save Profile'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // NOTES SECTION
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle(context, 'My Notes'),
                Text(
                  '${notes.length} notes',
                  style: TextStyle(color: secondaryText),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ADD NOTE
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: noteController,
                      textCapitalization:
                          TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Write a new note...',
                        prefixIcon: Icon(Icons.edit_note),
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => addNote(),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: addNote,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Note'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // NOTES LIST
            if (notes.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 35,
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.note_alt_outlined,
                      size: 55,
                      color: secondaryText,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No notes yet',
                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Add your first note above.',
                      style: TextStyle(
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...notes.map((note) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Checkbox(
                      value: note.isCompleted,
                      onChanged: (_) => toggleNote(note.id),
                    ),

                    title: Text(
                      note.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration: note.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: note.isCompleted
                            ? secondaryText
                            : null,
                      ),
                    ),

                    subtitle: Text(note.dateText),

                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                      ),
                      onPressed: () => deleteNote(note.id),
                    ),
                  ),
                );
              }),

            const SizedBox(height: 20),

            Center(
              child: Text(
                'Your notes are stored safely on this device.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: secondaryText,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(
    BuildContext context,
    String title,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: Theme.of(context)
            .textTheme
            .titleLarge
            ?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
