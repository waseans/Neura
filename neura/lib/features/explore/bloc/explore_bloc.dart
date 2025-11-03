import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:stream_transform/stream_transform.dart';

import '../../../data/models/note_model.dart';
import '../../../domain/repositories/note_repository.dart';

part 'explore_event.dart';
part 'explore_state.dart';

EventTransformer<E> debounceRestartable<E>(Duration duration) {
  return (events, mapper) {
    return restartable<E>().call(events.debounce(duration), mapper);
  };
}

class ExploreBloc extends Bloc<ExploreEvent, ExploreState> {
  final NoteRepository _noteRepository;

  ExploreBloc({required NoteRepository noteRepository})
    : _noteRepository = noteRepository,
      super(const ExploreState()) {
    on<ExploreNotesFetched>(_onPublicNotesFetched);
    on<ExploreSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: debounceRestartable(const Duration(milliseconds: 500)),
    );
  }

  Future<void> _onPublicNotesFetched(
    ExploreNotesFetched event,
    Emitter<ExploreState> emit,
  ) async {
    if (state.publicNotes.isEmpty) {
      emit(state.copyWith(status: ExploreStatus.loading));
    }
    try {
      final notes = await _noteRepository.getExploreNotes(
        query: state.searchQuery,
      );
      emit(state.copyWith(status: ExploreStatus.success, publicNotes: notes));
    } catch (e) {
      emit(state.copyWith(status: ExploreStatus.failure, error: e.toString()));
    }
  }

  Future<void> _onSearchQueryChanged(
    ExploreSearchQueryChanged event,
    Emitter<ExploreState> emit,
  ) async {
    emit(
      state.copyWith(searchQuery: event.query, status: ExploreStatus.loading),
    );
    add(ExploreNotesFetched());
  }
}
