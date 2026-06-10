//todo: cubit for details screen to fetch data with id (not finished)
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import '../../data/model/character_model.dart';
import '../../data/repository/character_repository.dart';

part 'character_details_state.dart';

class CharacterDetailsCubit extends Cubit<CharacterDetailsState> {
  final CharacterRepository _characterRepository;

  CharacterDetailsCubit(this._characterRepository)
    : super(CharacterDetailsInitialState());

  Future<void> getCharacterDetails({required int characterId}) async {
    emit(CharacterDetailsLoadingState());
    try {
      final character = await _characterRepository.getSingleCharacter(
        id: characterId,
      );
      character.fold(
        (failure) {
          emit(CharacterDetailsFailureState(errorMessage: failure.message));
        },

        (response) {
          emit(CharacterDetailsLoadedState(character: response));
        },
      );
    } catch (e) {
      emit(CharacterDetailsFailureState(errorMessage: e.toString()));
    }
  }
}
