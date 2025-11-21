import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_notes_plus/src/models/note.dart';
import 'package:my_notes_plus/src/pages/add_note_page.dart';
import 'package:my_notes_plus/src/pages/detail_note_page.dart';
import 'package:my_notes_plus/src/services/note_service.dart';

class HomePage extends StatefulWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;

  const HomePage({
    super.key,
    required this.onThemeChanged,
    required this.isDarkMode,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final NoteService _noteService = NoteService();
  List<Note> _notes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final notes = await _noteService.getNotes();
    setState(() {
      _notes = notes;
      _isLoading = false;
    });
  }

  Future<void> _addNote() async {
    final newNote = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddNotePage()),
    );

    if (newNote != null) {
      setState(() {
        _notes.add(newNote);
      });
      await _noteService.saveNotes(_notes);
    }
  }

  void _viewNote(Note note, int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailNotePage(note: note)),
    );

    if (result != null && result is Map) {
      if (result['action'] == 'delete') {
        setState(() {
          _notes.removeAt(index);
        });
        await _noteService.saveNotes(_notes);
      } else if (result['action'] == 'update') {
        setState(() {
          _notes[index] = result['note'];
        });
        await _noteService.saveNotes(_notes);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyNotes+'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.dark_mode : Icons.light_mode),
            onPressed: () => widget.onThemeChanged(!widget.isDarkMode),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _notes.isEmpty
                    ? const Center(child: Text('No notes yet. Tap + to add one!'))
                    : ListView.builder(
                        itemCount: _notes.length,
                        itemBuilder: (context, index) {
                          final note = _notes[index];
                          return ListTile(
                            title: Text(note.title),
                            subtitle: Text(
                              '''${DateFormat('dd/MM/yyyy').format(note.createdAt)}
${note.content}''',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => _viewNote(note, index),
                          );
                        },
                      ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'My Notes App by Miftah',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.6),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        child: const Icon(Icons.add),
      ),
    );
  }
}
