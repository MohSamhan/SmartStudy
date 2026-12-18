
import 'package:material_ui/material_ui.dart';
import 'database_helper.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Map<String, dynamic>> notes = [];

  final TextEditingController noteController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  // Load notes from SQLite
  Future<void> loadNotes() async {
    final savedNotes = await DatabaseHelper.instance.getNotes();

    if (!mounted) return;

    setState(() {
      notes = savedNotes;
    });
  }

  // Add a new note
  void addNote() {
    noteController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Note'),
          content: TextField(
            controller: noteController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Write your study note...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final content = noteController.text.trim();

                if (content.isEmpty) return;

                await DatabaseHelper.instance.insertNote(content);

                if (!mounted || !dialogContext.mounted) return;

                Navigator.pop(dialogContext);
                await loadNotes();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Delete a note
  Future<void> deleteNote(int id) async {
    await DatabaseHelper.instance.deleteNote(id);
    await loadNotes();
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        backgroundColor: Colors.white,
      ),
      body: notes.isEmpty
          ? const Center(
              child: Text('No notes added yet'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];

                return Card(
                  child: ListTile(
                    title: Text(note['content']),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        deleteNote(note['id']);
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addNote,
        icon: const Icon(Icons.add),
        label: const Text('Add Note'),
      ),
    );
  }
}
