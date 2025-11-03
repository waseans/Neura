part of 'explore_bloc.dart';

enum ExploreStatus { initial, loading, success, failure }

class ExploreState extends Equatable {
  final ExploreStatus status;
  final List<NoteModel> publicNotes;
  final String searchQuery;
  final String? error;

  const ExploreState({
    this.status = ExploreStatus.initial,
    this.publicNotes = const [],
    this.searchQuery = '',
    this.error,
  });

  ExploreState copyWith({
    ExploreStatus? status,
    List<NoteModel>? publicNotes,
    String? searchQuery,
    String? error,
  }) {
    return ExploreState(
      status: status ?? this.status,
      publicNotes: publicNotes ?? this.publicNotes,
      searchQuery: searchQuery ?? this.searchQuery,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, publicNotes, searchQuery, error];
}
