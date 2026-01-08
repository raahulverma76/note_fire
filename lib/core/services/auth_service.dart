import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
  Future<void> register(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // create user doc in Firestore
    await _db.collection('users').doc(cred.user!.uid).set({
      'email': email,
      'role': 'user',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  String get uid => _auth.currentUser!.uid;

  Future<String> getUserRole() async {
    final uid = _auth.currentUser!.uid;
    final ref = _db.collection('users').doc(uid);
    final doc = await ref.get();

    // AUTO CREATE USER DOC
    if (!doc.exists) {
      await ref.set({
        'email': _auth.currentUser!.email,
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return 'user';
    }

    return doc.data()?['role'] ?? 'user';
  }
}
