part of 'character_details_cubit.dart';

@immutable
sealed class CharacterDetailsState extends Equatable {
  const CharacterDetailsState();

  @override
  List<Object?> get props => [];
}

final class CharacterDetailsInitialState extends CharacterDetailsState {}

final class CharacterDetailsLoadingState extends CharacterDetailsState {}

final class CharacterDetailsLoadedState extends CharacterDetailsState {
  final CharacterModel character;

  const CharacterDetailsLoadedState({required this.character});

  @override
  List<Object?> get props => [character];
}

final class CharacterDetailsFailureState extends CharacterDetailsState {
  final String errorMessage;

  const CharacterDetailsFailureState({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}
