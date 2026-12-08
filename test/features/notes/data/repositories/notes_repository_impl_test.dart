import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/data/repositories/notes_repository_impl.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

void main() {
  test('watchNotes when signed out: the stream fails with AuthFailure', () {
    final auth = MockFirebaseAuth();
    when(() => auth.currentUser).thenReturn(null);
    final repository = NotesRepositoryImpl(auth, MockFirebaseFirestore());

    // Must not throw while building the stream: the Cubit only listens
    // for stream errors.
    final stream = repository.watchNotes('sub-1');

    expect(stream, emitsError(isA<AuthFailure>()));
  });
}
