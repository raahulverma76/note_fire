abstract class NotesState {}

class NotesLoading extends NotesState {}

class NotesLoaded extends NotesState {
  final List docs;
  NotesLoaded(this.docs);
}
