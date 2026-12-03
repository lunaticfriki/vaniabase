import 'package:core/modules/notes/domain/entities/note.dart';
import 'package:core/modules/notes/domain/value_objects/note_body.dart';
import 'package:core/modules/notes/domain/value_objects/note_folder_id.dart';
import 'package:core/modules/notes/domain/value_objects/note_title.dart';

import '../../../identity/domain/entities/user_mother.dart';

class NoteMother {
  static Note random() => shoppingList();

  static Note empty() => Note.empty();

  static Note shoppingList({NoteFolderId? folderId}) => Note.create(
        ownerId: UserMother.random().id,
        folderId: folderId ?? NoteFolderId.generate(),
        title: NoteTitle.create('Shopping list'),
        body: NoteBody.create('Milk, eggs, coffee'),
      );

  static Note withoutBody({NoteFolderId? folderId}) => Note.create(
        ownerId: UserMother.random().id,
        folderId: folderId ?? NoteFolderId.generate(),
        title: NoteTitle.create('Ideas'),
      );
}
