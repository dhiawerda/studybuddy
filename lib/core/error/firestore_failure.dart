import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'failure.dart';

/// Maps a Firestore error to a [Failure] whose message can be shown as is.
/// Used by the data layer only.
Failure firestoreFailure(
  FirebaseException e, {
  String notFound = 'Not found.',
}) => switch (e.code) {
  'unavailable' ||
  'deadline-exceeded' => const NetworkFailure('No connection. Try again.'),
  'permission-denied' ||
  'unauthenticated' => const AuthFailure('Please sign in again.'),
  'not-found' => NotFoundFailure(notFound),
  _ => const NetworkFailure('Something went wrong. Try again.'),
};

/// Replaces Firestore errors in a live stream with a [Failure].
Stream<T> withFailures<T>(Stream<T> stream) => stream.transform(
  StreamTransformer<T, T>.fromHandlers(
    handleError: (error, stackTrace, sink) => sink.addError(
      error is FirebaseException ? firestoreFailure(error) : error,
      stackTrace,
    ),
  ),
);

/// Starts a Firestore write without waiting for the server.
///
/// Firestore applies the write to its local cache at once (the live lists
/// update immediately) and sends it when online. Offline, waiting for the
/// server would leave the UI spinning, and spec F2 § 7 says queued writes
/// show no error. If the server later rejects the write, Firestore rolls the
/// local change back and the live lists correct themselves.
///
/// On purpose, every error of [write] is dropped, server rejections
/// included (`permission-denied`, `not-found`…): by then the user has left
/// the screen. A caller that must report a rejection checks before calling
/// this (see `NotesRepositoryImpl.updateNote`).
void queueWrite(Future<void> write) =>
    unawaited(write.catchError((Object _) {}));
