import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _reportTile(
              title: 'Total Users',
              stream: db.collection('users').snapshots(),
            ),
            _reportTile(
              title: 'Total Notes',
              stream: db.collection('notes').snapshots(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reportTile({
    required String title,
    required Stream<QuerySnapshot> stream,
  }) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        final count = snapshot.data?.docs.length ?? 0;
        return Card(
          child: ListTile(
            title: Text(title),
            trailing: Text(
              count.toString(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }
}
