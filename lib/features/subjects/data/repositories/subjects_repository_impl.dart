import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/firestore_failure.dart';
import '../../domain/entities/subject.dart';
import '../../domain/repositories/subjects_repository.dart';
import '../models/subject_model.dart';

class SubjectsRepositoryImpl implements SubjectsRepository {
  SubjectsRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Firestore batches hold at most 500 writes (spec F2 § 7).
  static const int _batchSize = 500;

  CollectionReference<Map<String, dynamic>> get _subjects {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthFailure('Please sign in again.');
    return _firestore.collection('users').doc(uid).collection('subjects');
  }

  CollectionReference<Map<String, dynamic>> _notes(String subjectId) =>
      _subjects.doc(subjectId).collection('notes');

  @override
  Stream<List<Subject>> watchSubjects() {
    final CollectionReference<Map<String, dynamic>> subjects;
    try {
      subjects = _subjects;
    } on Failure catch (failure) {
      // Signed out: report it on the stream, where the Cubit listens.
      return Stream.error(failure);
    }
    return withFailures(
      subjects
          .orderBy('createdAt')
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs)
                SubjectModel.fromMap(doc.id, doc.data()).toEntity(),
            ],
          ),
    );
  }

  @override
  Future<void> createSubject({
    required String name,
    required int colorValue,
  }) async {
    final model = SubjectModel(id: '', name: name, colorValue: colorValue);
    queueWrite(
      _subjects.doc().set({
        ...model.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  @override
  Future<void> renameSubject({required String id, required String name}) async {
    queueWrite(_subjects.doc(id).update({'name': name}));
  }

  @override
  Future<void> deleteSubject(String id) async {
    try {
      // Online: reads from the server. Offline: from the local cache.
      final notes = await _notes(id).get();
      final docs = notes.docs;
      for (var start = 0; start < docs.length; start += _batchSize) {
        final batch = _firestore.batch();
        for (final doc in docs.skip(start).take(_batchSize)) {
          batch.delete(doc.reference);
        }
        queueWrite(batch.commit());
      }
      queueWrite(_subjects.doc(id).delete());
    } on FirebaseException catch (e) {
      throw firestoreFailure(e);
    }
  }

  @override
  Future<int> countNotes(String subjectId) async {
    try {
      final result = await _notes(subjectId).count().get();
      return result.count ?? 0;
    } on FirebaseException catch (e) {
      if (e.code != 'unavailable') throw firestoreFailure(e);
      // Offline: count the notes in the local cache instead.
      try {
        final cached = await _notes(subjectId)
            .get(const GetOptions(source: Source.cache));
        return cached.size;
      } on FirebaseException catch (e) {
        throw firestoreFailure(e);
      }
    }
  }
}
