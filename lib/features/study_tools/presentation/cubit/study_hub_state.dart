import 'package:equatable/equatable.dart';

import '../../../notes/domain/entities/note.dart';
import '../../domain/validators/study_tools_validators.dart';

enum StudyHubStatus { loading, ready, notFound, failure }

class StudyHubState extends Equatable {
  const StudyHubState({
    this.status = StudyHubStatus.loading,
    this.note,
    this.errorMessage,
  });

  final StudyHubStatus status;
  final Note? note;
  final String? errorMessage;

  /// AC2: the AI tools need a note of at least 200 characters. The use
  /// cases enforce the same rule; this only enables the buttons.
  bool get canUseAi {
    final note = this.note;
    return note != null &&
        StudyToolsValidators.noteContent(note.content) == null;
  }

  @override
  List<Object?> get props => [status, note, errorMessage];
}
