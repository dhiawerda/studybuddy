import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/firestore_failure.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import '../models/note_model.dart';

class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const String _deleted = 'This note was deleted';

  CollectionReference<Map<String, dynamic>> _notes(String subjectId) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthFailure('Please sign in again.');
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('subjects')
        .doc(subjectId)
        .collection('notes');
  }

  @override
  Stream<List<Note>> watchNotes(String subjectId) => withFailures(
    _notes(subjectId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              NoteModel.fromMap(doc.id, subjectId, doc.data()).toEntity(),
          ],
        ),
  );

  @override
  Future<Note> getNote({
    required String subjectId,
    required String noteId,
  }) async {
    try {
      final doc = await _notes(subjectId).doc(noteId).get();
      final data = doc.data();
      if (data == null) throw const NotFoundFailure(_deleted);
      return NoteModel.fromMap(doc.id, subjectId, data).toEntity();
    } on FirebaseException catch (e) {
      throw firestoreFailure(e, notFound: _deleted);
    }
  }

  @override
  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  }) async {
    final model = NoteModel(
      id: '',
      subjectId: subjectId,
      title: title,
      content: content,
    );
    queueWrite(
      _notes(subjectId).doc().set({
        ...model.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  @override
  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    final model = NoteModel(
      id: noteId,
      subjectId: subjectId,
      title: title,
      content: content,
    );
    queueWrite(
      _notes(subjectId).doc(noteId).update({
        ...model.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  @override
  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    queueWrite(_notes(subjectId).doc(noteId).delete());
  }

  @override
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  }) async {
    // Not 'updatedAt': the note itself did not change (spec F3 AC5).
    queueWrite(
      _notes(subjectId).doc(noteId).update({
        'summary': summary,
        'summaryUpdatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }
}
