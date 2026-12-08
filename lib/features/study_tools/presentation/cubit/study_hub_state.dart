import 'package:equatable/equatable.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../notes/domain/entities/note.dart';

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

  /// AC2: the AI tools need a note of at least 200 characters.
  bool get canUseAi =>
      (note?.content.trim().length ?? 0) >= AiConfig.minNoteLength;

  @override
  List<Object?> get props => [status, note, errorMessage];
}
