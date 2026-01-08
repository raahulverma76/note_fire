import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';

import '../../core/services/auth_service.dart';
import '../../core/services/note_service.dart';

import '../../data/models/note_model.dart';

import '../auth/login_screen.dart';
import '../admin/reports_screen.dart';
import 'add_edit_note_screen.dart';

class NotesScreen extends StatelessWidget {
  final bool isAdmin;
  const NotesScreen({super.key, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final service = NoteService();

    final Stream<QuerySnapshot> stream =
    isAdmin ? service.allNotes() : service.userNotes(auth.uid);

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoggedOut) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('NB Notes'),
          actions: [
            // 🔥 ADMIN REPORT BUTTON
            if (isAdmin)
              IconButton(
                icon: const Icon(Icons.bar_chart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ReportsScreen(),
                    ),
                  );
                },
              ),

            // 🔴 LOGOUT
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                context.read<AuthBloc>().add(LogoutRequested());
              },
            ),
          ],
        ),

        // ➕ ADD NOTE (only user)
        floatingActionButton: isAdmin
            ? null
            : FloatingActionButton(
          child: const Icon(Icons.add),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddEditNoteScreen(),
              ),
            );
          },
        ),

        body: StreamBuilder<QuerySnapshot>(
          stream: stream,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snap.hasData || snap.data!.docs.isEmpty) {
              return const Center(child: Text('No notes found'));
            }

            return ListView(
              padding: const EdgeInsets.all(12),
              children: snap.data!.docs.map((doc) {
                final note = NoteModel.fromFirestore(doc);

                return Card(
                  child: ListTile(
                    title: Text(note.title),
                    subtitle: Text(
                      note.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // ✏️ EDIT + 🗑 DELETE
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddEditNoteScreen(note: note),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await service.deleteNote(note.id);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}
