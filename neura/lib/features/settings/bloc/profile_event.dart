part of 'profile_bloc.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object> get props => [];
}

/// Dispatched to fetch the user's profile data.
class ProfileFetched extends ProfileEvent {}
