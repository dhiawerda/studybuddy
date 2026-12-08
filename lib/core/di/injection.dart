import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/register.dart';
import '../../features/auth/domain/usecases/send_password_reset.dart';
import '../../features/auth/domain/usecases/sign_in.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/update_display_name.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/cubit/auth_notice.dart';
import '../../features/auth/presentation/cubit/forgot_password_cubit.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/cubit/profile_cubit.dart';
import '../../features/auth/presentation/cubit/register_cubit.dart';
import '../../features/notes/data/repositories/notes_repository_impl.dart';
import '../../features/notes/domain/repositories/notes_repository.dart';
import '../../features/notes/domain/usecases/create_note.dart';
import '../../features/notes/domain/usecases/delete_note.dart';
import '../../features/notes/domain/usecases/get_note.dart';
import '../../features/notes/domain/usecases/update_note.dart';
import '../../features/notes/domain/usecases/watch_notes.dart';
import '../../features/notes/presentation/cubit/note_editor_cubit.dart';
import '../../features/notes/presentation/cubit/notes_cubit.dart';
import '../../features/subjects/data/repositories/subjects_repository_impl.dart';
import '../../features/subjects/domain/repositories/subjects_repository.dart';
import '../../features/subjects/domain/usecases/count_notes.dart';
import '../../features/subjects/domain/usecases/create_subject.dart';
import '../../features/subjects/domain/usecases/delete_subject.dart';
import '../../features/subjects/domain/usecases/rename_subject.dart';
import '../../features/subjects/domain/usecases/watch_subjects.dart';
import '../../features/study_tools/data/repositories/study_ai_repository_impl.dart';
import '../../features/study_tools/domain/repositories/study_ai_repository.dart';
import '../../features/study_tools/domain/usecases/generate_flashcards.dart';
import '../../features/study_tools/domain/usecases/generate_quiz.dart';
import '../../features/study_tools/domain/usecases/summarize_note.dart';
import '../../features/study_tools/presentation/cubit/flashcards_cubit.dart';
import '../../features/study_tools/presentation/cubit/quiz_cubit.dart';
import '../../features/study_tools/presentation/cubit/study_hub_cubit.dart';
import '../../features/study_tools/presentation/cubit/summary_cubit.dart';
import '../../features/subjects/presentation/cubit/subjects_cubit.dart';
import '../ai/ai_config.dart';

/// Service locator used by the whole app.
final sl = GetIt.instance;

/// Registers every dependency. Called once from `main()`.
///
/// Repositories and use cases: lazy singletons. Cubits: factories.
Future<void> initDependencies() async {
  // external
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  _initAuth();
  _initSubjects();
  _initNotes();
  _initStudyTools();
}

void _initAuth() {
  sl
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => SignIn(sl()))
    ..registerLazySingleton(() => Register(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    ..registerLazySingleton(() => SendPasswordReset(sl()))
    ..registerLazySingleton(() => UpdateDisplayName(sl()))
    ..registerLazySingleton(() => WatchAuthState(sl()))
    ..registerLazySingleton(() => GetCurrentUser(sl()))
    ..registerLazySingleton(AuthNotice.new)
    ..registerFactory(() => LoginCubit(sl()))
    ..registerFactory(() => RegisterCubit(sl(), sl()))
    ..registerFactory(() => ForgotPasswordCubit(sl()))
    ..registerFactory(() => ProfileCubit(sl(), sl(), sl()));
}

void _initSubjects() {
  sl
    ..registerLazySingleton<SubjectsRepository>(
      () => SubjectsRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => WatchSubjects(sl()))
    ..registerLazySingleton(() => CreateSubject(sl()))
    ..registerLazySingleton(() => RenameSubject(sl()))
    ..registerLazySingleton(() => DeleteSubject(sl()))
    ..registerLazySingleton(() => CountNotes(sl()))
    ..registerFactory(() => SubjectsCubit(sl(), sl(), sl(), sl(), sl()));
}

void _initNotes() {
  sl
    ..registerLazySingleton<NotesRepository>(
      () => NotesRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => WatchNotes(sl()))
    ..registerLazySingleton(() => GetNote(sl()))
    ..registerLazySingleton(() => CreateNote(sl()))
    ..registerLazySingleton(() => UpdateNote(sl()))
    ..registerLazySingleton(() => DeleteNote(sl()))
    ..registerFactory(() => NotesCubit(sl(), sl(), sl(), sl(), sl()))
    ..registerFactory(() => NoteEditorCubit(sl(), sl(), sl(), sl()));
}

void _initStudyTools() {
  sl
    // Gemini Developer API backend; App Check tokens are added automatically.
    ..registerLazySingleton<GenerativeModel>(
      () => FirebaseAI.googleAI().generativeModel(model: AiConfig.model),
    )
    ..registerLazySingleton<StudyAiRepository>(
      () => StudyAiRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => SummarizeNote(sl(), sl()))
    ..registerLazySingleton(() => GenerateQuiz(sl()))
    ..registerLazySingleton(() => GenerateFlashcards(sl()))
    ..registerFactory(() => StudyHubCubit(sl()))
    ..registerFactory(() => SummaryCubit(sl()))
    ..registerFactory(() => QuizCubit(sl()))
    ..registerFactory(() => FlashcardsCubit(sl()));
}
