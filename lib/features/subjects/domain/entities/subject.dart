import 'package:equatable/equatable.dart';

class Subject extends Equatable {
  const Subject({
    required this.id,
    required this.name,
    required this.colorValue,
    this.createdAt,
  });

  final String id;
  final String name;

  /// ARGB color, one of the 8 colors of `SubjectPalette`.
  final int colorValue;

  /// Null for a moment after creation, until Firestore sets the server time.
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, name, colorValue, createdAt];
}
