part of 'explore_bloc.dart';

abstract class ExploreEvent extends Equatable {
  const ExploreEvent();
  @override
  List<Object> get props => [];
}

class ExploreNotesFetched extends ExploreEvent {}

class ExploreSearchQueryChanged extends ExploreEvent {
  final String query;
  const ExploreSearchQueryChanged(this.query);
  @override
  List<Object> get props => [query];
}
