sealed class NoteMoveTarget {
  const NoteMoveTarget();
}

class ExistingFolderTarget extends NoteMoveTarget {
  const ExistingFolderTarget(this.folderId);

  final String folderId;

  @override
  bool operator ==(Object other) =>
      other is ExistingFolderTarget && other.folderId == folderId;

  @override
  int get hashCode => folderId.hashCode;
}

class NewFolderTarget extends NoteMoveTarget {
  const NewFolderTarget(this.name);

  final String name;

  @override
  bool operator ==(Object other) =>
      other is NewFolderTarget && other.name == name;

  @override
  int get hashCode => name.hashCode;
}
