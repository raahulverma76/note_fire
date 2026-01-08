import 'package:flutter/material.dart';
import '../../data/models/note_model.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/note_service.dart';

class AddEditNoteScreen extends StatefulWidget {
  final NoteModel? note; // 👈 ADD THIS

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}


class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final title = TextEditingController();
  final content = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final service = NoteService();

    return Scaffold(
      appBar: AppBar(title: const Text('Add Note')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
            TextField(controller: content, decoration: const InputDecoration(labelText: 'Content')),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (title.text.trim().isEmpty || content.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Title & content required')),
                  );
                  return;
                }

                // 🧠 DECISION: ADD vs EDIT
                if (widget.note == null) {
                  // ➕ ADD NEW NOTE
                  await service.addNote(
                    title: title.text.trim(),
                    content: content.text.trim(),
                    userId: auth.uid,
                  );
                } else {
                  // ✏️ UPDATE EXISTING NOTE
                  await service.updateNote(
                    id: widget.note!.id,
                    title: title.text.trim(),
                    content: content.text.trim(),
                  );
                }

                Navigator.pop(context);
              },
              child: Text(widget.note == null ? 'Add Note' : 'Update Note'),
            ),
          ],
        ),
      ),
    );
  }
}
