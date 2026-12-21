import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:frontend/modules/catalog/application/backup/catalog_backup_read_service.dart';
import 'package:frontend/modules/catalog/application/item/item_read_service.dart';
import 'package:frontend/modules/catalog/application/item/item_write_service.dart';
import 'package:frontend/modules/catalog/infrastructure/firestore_item_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/modules/identity/application/identity_write_service.dart';
import 'package:frontend/modules/identity/application/remembered_accounts_repository.dart';
import 'package:frontend/modules/identity/infrastructure/firebase_identity_repository.dart';
import 'package:frontend/modules/identity/infrastructure/local_remembered_accounts_repository.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_service.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_write_service.dart';
import 'package:frontend/modules/kakebo/application/backup/kakebo_backup_read_service.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_service.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_write_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_write_service.dart';
import 'package:frontend/modules/kakebo/infrastructure/firestore_kakebo_repository.dart';
import 'package:frontend/modules/notes/application/backup/notes_backup_read_service.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_service.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_write_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:frontend/modules/notes/infrastructure/firestore_note_repository.dart';
import 'package:frontend/modules/tasks/application/backup/tasks_backup_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';
import 'package:frontend/modules/tasks/infrastructure/firestore_task_repository.dart';
import 'package:frontend/shared/rich_text_editor/markdown_rich_text_codec.dart';
import 'package:frontend/shared/rich_text_editor/quill/quill_rich_text_editor.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_editor.dart';
import 'package:frontend/shared/session/session_state_service.dart';
import 'package:frontend/shared/theme/accent_color_state_service.dart';
import 'package:frontend/shared/theme/theme_state_service.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );
  getIt.registerLazySingleton<FirebaseStorage>(() => FirebaseStorage.instance);

  getIt.registerSingleton<SharedPreferences>(
    await SharedPreferences.getInstance(),
  );

  getIt.registerLazySingleton<SessionStateService>(
    () => SessionStateService(getIt<FirebaseAuth>()),
  );
  getIt.registerLazySingleton<ThemeStateService>(
    () => ThemeStateService(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<AccentColorStateService>(
    () => AccentColorStateService(getIt<SharedPreferences>()),
  );

  getIt.registerLazySingleton<MarkdownRichTextCodec>(
    () => const MarkdownRichTextCodec(),
  );
  getIt.registerLazySingleton<RichTextEditor>(
    () => QuillRichTextEditor(getIt<MarkdownRichTextCodec>()),
  );

  getIt.registerLazySingleton<FirebaseIdentityRepository>(
    () => FirebaseIdentityRepository(getIt<FirebaseAuth>()),
  );
  getIt.registerFactory<IdentityWriteService>(
    () => getIt<FirebaseIdentityRepository>(),
  );

  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  getIt.registerLazySingleton<LocalRememberedAccountsRepository>(
    () => LocalRememberedAccountsRepository(
      getIt<SharedPreferences>(),
      getIt<FlutterSecureStorage>(),
    ),
  );
  getIt.registerFactory<RememberedAccountsRepository>(
    () => getIt<LocalRememberedAccountsRepository>(),
  );

  getIt.registerLazySingleton<FirestoreItemRepository>(
    () => FirestoreItemRepository(
      getIt<FirebaseFirestore>(),
      getIt<FirebaseAuth>(),
      getIt<FirebaseStorage>(),
    ),
  );
  getIt.registerFactory<ItemReadService>(
    () => getIt<FirestoreItemRepository>(),
  );
  getIt.registerFactory<ItemWriteService>(
    () => getIt<FirestoreItemRepository>(),
  );
  getIt.registerFactory<CatalogBackupReadService>(
    () => getIt<FirestoreItemRepository>(),
  );

  getIt.registerLazySingleton<FirestoreNoteRepository>(
    () => FirestoreNoteRepository(
      getIt<FirebaseFirestore>(),
      getIt<FirebaseAuth>(),
    ),
  );
  getIt.registerFactory<NoteReadService>(
    () => getIt<FirestoreNoteRepository>(),
  );
  getIt.registerFactory<NoteFolderReadService>(
    () => getIt<FirestoreNoteRepository>(),
  );
  getIt.registerFactory<NoteWriteService>(
    () => getIt<FirestoreNoteRepository>(),
  );
  getIt.registerFactory<NoteFolderWriteService>(
    () => getIt<FirestoreNoteRepository>(),
  );
  getIt.registerFactory<NotesBackupReadService>(
    () => getIt<FirestoreNoteRepository>(),
  );

  getIt.registerLazySingleton<FirestoreTaskRepository>(
    () => FirestoreTaskRepository(
      getIt<FirebaseFirestore>(),
      getIt<FirebaseAuth>(),
    ),
  );
  getIt.registerFactory<TaskReadService>(
    () => getIt<FirestoreTaskRepository>(),
  );
  getIt.registerFactory<TaskWriteService>(
    () => getIt<FirestoreTaskRepository>(),
  );
  getIt.registerFactory<TasksBackupReadService>(
    () => getIt<FirestoreTaskRepository>(),
  );

  getIt.registerLazySingleton<FirestoreKakeboRepository>(
    () => FirestoreKakeboRepository(
      getIt<FirebaseFirestore>(),
      getIt<FirebaseAuth>(),
    ),
  );
  getIt.registerFactory<BankAccountReadService>(
    () => getIt<FirestoreKakeboRepository>(),
  );
  getIt.registerFactory<BankAccountWriteService>(
    () => getIt<FirestoreKakeboRepository>(),
  );
  getIt.registerFactory<MovementCategoryReadService>(
    () => getIt<FirestoreKakeboRepository>(),
  );
  getIt.registerFactory<MovementCategoryWriteService>(
    () => getIt<FirestoreKakeboRepository>(),
  );
  getIt.registerFactory<MovementReadService>(
    () => getIt<FirestoreKakeboRepository>(),
  );
  getIt.registerFactory<MovementWriteService>(
    () => getIt<FirestoreKakeboRepository>(),
  );
  getIt.registerFactory<KakeboBackupReadService>(
    () => getIt<FirestoreKakeboRepository>(),
  );
}
