abstract class NotesEvent {}

class LoadNotes extends NotesEvent {
  final bool isAdmin;
  final String uid;
  LoadNotes(this.isAdmin, this.uid);
}
