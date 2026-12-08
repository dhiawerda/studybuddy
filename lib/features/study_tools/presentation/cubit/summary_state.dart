import 'package:equatable/equatable.dart';

enum SummaryStatus { idle, loading, success, failure }

class SummaryState extends Equatable {
  const SummaryState({
    this.status = SummaryStatus.idle,
    this.summary,
    this.generatedAt,
    this.isStale = false,
    this.errorMessage,
  });

  final SummaryStatus status;

  /// One bullet point per line.
  final String? summary;

  /// Null for a moment after saving, until Firestore sets the server time.
  final DateTime? generatedAt;

  /// AC5: the note was edited after this summary was generated.
  final bool isStale;

  final String? errorMessage;

  /// The bullet texts without their "•".
  List<String> get bullets => [
    for (final line in (summary ?? '').split('\n'))
      if (line.trim().isNotEmpty) line.replaceFirst(RegExp(r'^•\s*'), ''),
  ];

  @override
  List<Object?> get props => [
    status,
    summary,
    generatedAt,
    isStale,
    errorMessage,
  ];
}
