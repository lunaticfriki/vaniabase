import 'package:core/modules/notes/domain/entities/note_folder.dart';
import 'package:core/modules/notes/domain/value_objects/folder_name.dart';

import '../../../identity/domain/entities/user_mother.dart';

class NoteFolderMother {
  static NoteFolder random() => notes();

  static NoteFolder empty() => NoteFolder.empty();

  static NoteFolder notes() => NoteFolder.create(
        ownerId: UserMother.random().id,
        name: FolderName.create('Notes'),
      );

  static NoteFolder recipes() => NoteFolder.create(
        ownerId: UserMother.random().id,
        name: FolderName.create('Recipes'),
      );
}
