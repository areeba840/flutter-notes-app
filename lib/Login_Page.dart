import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _noteController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add a note to Firestore
  void _addNote() async {
    if (_noteController.text.isNotEmpty) {
      await _firestore.collection('notes').add({
        'note': _noteController.text,
        'timestamp': FieldValue.serverTimestamp(),
      });
      _noteController.clear();  // Clear the input field after adding
    }
  }

  // Stream to get notes from Firestore
  Stream<QuerySnapshot> _getNotes() {
    return _firestore.collection('notes').orderBy('timestamp').snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notes App'),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: TextField(
              controller: _noteController,
              decoration: InputDecoration(
                hintText: 'Enter a new note',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: _addNote,
            child: Text('Add Note'),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _getNotes(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text('No notes available.'));
                }

                final notes = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index]['note'];
                    return ListTile(
                      title: Text(note),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

