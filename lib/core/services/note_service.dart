
import 'package:cloud_firestore/cloud_firestore.dart';

class NoteService {
  final _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot> userNotes(String uid) {
    return _db
        .collection('notes')
        .where('userId', isEqualTo: uid)
        .snapshots();
  }

  Stream<QuerySnapshot> allNotes() {
    return _db.collection('notes').snapshots();
  }

  Future<void> addNote({
    required String title,
    required String content,
    required String userId,
  }) async {
    await _db.collection('notes').add({
      'title': title,
      'content': content,
      'userId': userId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateNote({
    required String id,
    required String title,
    required String content,
  }) async {
    await _db.collection('notes').doc(id).update({
      'title': title,
      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteNote(String id) {
    return _db.collection('notes').doc(id).delete();
  }
}
