import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/note_service.dart';
import 'notes_event.dart';
import 'notes_state.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  final NoteService _service = NoteService();

  NotesBloc() : super(NotesLoading()) {
    on<LoadNotes>(_load);
  }

  void _load(LoadNotes e, Emitter emit) {
    emit(NotesLoading());
    final stream =
    e.isAdmin ? _service.allNotes() : _service.userNotes(e.uid);

    stream.listen((snap) {
      emit(NotesLoaded(snap.docs));
    });
  }
}
