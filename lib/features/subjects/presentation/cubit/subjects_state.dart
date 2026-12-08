import 'package:equatable/equatable.dart';

import '../../domain/entities/subject.dart';

/// Loading the live list of subjects.
enum SubjectsStatus { initial, loading, success, failure }

/// The "New subject" / "Rename subject" sheet.
enum SubjectFormStatus { idle, saving, saved }

class SubjectsState extends Equatable {
  const SubjectsState({
    this.status = SubjectsStatus.initial,
    this.subjects = const [],
    this.errorMessage,
    this.formStatus = SubjectFormStatus.idle,
    this.nameError,
    this.actionMessage,
  });

  final SubjectsStatus status;
  final List<Subject> subjects;

  /// Why the list could not be loaded (shown with a retry button).
  final String? errorMessage;

  final SubjectFormStatus formStatus;
  final String? nameError;

  /// A failed create / rename / delete, shown once in a snackbar.
  final String? actionMessage;

  Subject? subjectById(String id) {
    for (final subject in subjects) {
      if (subject.id == id) return subject;
    }
    return null;
  }

  /// [errorMessage], [nameError] and [actionMessage] are cleared unless
  /// passed again.
  SubjectsState copyWith({
    SubjectsStatus? status,
    List<Subject>? subjects,
    String? errorMessage,
    SubjectFormStatus? formStatus,
    String? nameError,
    String? actionMessage,
  }) => SubjectsState(
    status: status ?? this.status,
    subjects: subjects ?? this.subjects,
    errorMessage: errorMessage,
    formStatus: formStatus ?? this.formStatus,
    nameError: nameError,
    actionMessage: actionMessage,
  );

  @override
  List<Object?> get props => [
    status,
    subjects,
    errorMessage,
    formStatus,
    nameError,
    actionMessage,
  ];
}
