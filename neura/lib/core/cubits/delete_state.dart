part of 'delete_cubit.dart';

abstract class DeleteState extends Equatable {
  const DeleteState();
  @override
  List<Object> get props => [];
}

class DeleteInitial extends DeleteState {}

class DeleteInProgress extends DeleteState {}

class DeleteSuccess extends DeleteState {}

class DeleteFailure extends DeleteState {
  final String error;
  const DeleteFailure(this.error);
  @override
  List<Object> get props => [error];
}
