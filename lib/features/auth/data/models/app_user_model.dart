import '../../domain/entities/app_user.dart';

/// Firestore shape of `users/{uid}`. `createdAt` is written by the repository
/// with a server timestamp.
class AppUserModel {
  const AppUserModel({
    required this.id,
    required this.email,
    required this.displayName,
  });

  factory AppUserModel.fromMap(String id, Map<String, dynamic> map) =>
      AppUserModel(
        id: id,
        email: map['email'] as String? ?? '',
        displayName: map['displayName'] as String? ?? '',
      );

  final String id;
  final String email;
  final String displayName;

  Map<String, dynamic> toMap() => {'displayName': displayName, 'email': email};

  AppUser toEntity() => AppUser(id: id, email: email, displayName: displayName);
}
