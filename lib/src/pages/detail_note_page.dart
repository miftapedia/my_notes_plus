import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_notes_plus/src/models/note.dart';
import 'package:my_notes_plus/src/pages/edit_note_page.dart';

class DetailNotePage extends StatefulWidget {
  final Note note;

  const DetailNotePage({super.key, required this.note});

  @override
  State<DetailNotePage> createState() => _DetailNotePageState();
}

class _DetailNotePageState extends State<DetailNotePage> {
  late Note _note;

  @override
  void initState() {
    super.initState();
    _note = widget.note;
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Note'),
          content: const Text('Apakah Anda yakin ingin menghapus catatan ini?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Delete'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                Navigator.pop(context, {'action': 'delete'});
              },
            ),
          ],
        );
      },
    );
  }

  void _editNote(BuildContext context) async {
    final updatedNote = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditNotePage(note: _note)),
    );

    if (updatedNote != null) {
      if (!mounted) return;
      // Pop detail page and pass updated note back to home page
      Navigator.pop(context, {'action': 'update', 'note': updatedNote});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_note.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editNote(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _showDeleteDialog(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Created: ${DateFormat('dd/MM/yyyy').format(_note.createdAt)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Expanded(child: SingleChildScrollView(child: Text(_note.content))),
          ],
        ),
      ),
    );
  }
}
