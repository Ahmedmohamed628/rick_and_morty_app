import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/error_handler.dart';
import '../character_api_service_modified.dart';
import '../model/character_model.dart';
import '../model/character_response_model.dart';

class CharacterRepository {
  final CharacterApiServiceModified _characterApiServiceModified;

  CharacterRepository(this._characterApiServiceModified);

  //todo: get & filtering data with pagination case (using dartz package for error handling) =>
  Future<Either<Failure, CharacterResponseModel>> getCharacters({
    required int page,
    String? name,
    String? status,
    String? species,
    String? type,
    String? gender,
  }) async {
    try {
      final Map<String, dynamic> rawJson = await _characterApiServiceModified
          .getCharactersData(
            page: page,
            name: name,
            gender: gender,
            species: species,
            status: status,
            type: type,
          );

      final CharacterResponseModel responseModel =
          CharacterResponseModel.fromJson(rawJson);
      return Right(responseModel);
    } on ApiError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(
        const ServerFailure("Failed to process character data, parsing error."),
      );
    }
  }

  // get single character details case => (for deep links / updated status / ...)
  // todo: if we needed to update the details screen to fetch data based on character ID instead of passing the whole character model as argument.
  Future<Either<Failure, CharacterModel>> getSingleCharacter({
    required int id,
  }) async {
    try {
      Map<String, dynamic> rawJson = await _characterApiServiceModified
          .getSingleCharacter(id: id);
      final CharacterModel characterModel = CharacterModel.fromJson(rawJson);
      return right(characterModel);
    } on ApiError catch (e) {
      return left(ServerFailure(e.message));
    } catch (e) {
      return left(const ServerFailure('failed to load character details.'));
    }
  }
}
