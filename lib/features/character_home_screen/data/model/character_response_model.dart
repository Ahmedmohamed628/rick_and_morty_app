import 'info_model.dart';
import 'character_model.dart';

class CharacterResponseModel {
  final List<CharacterModel> results;
  final InfoModel info;

  CharacterResponseModel({required this.results, required this.info});

  factory CharacterResponseModel.fromJson(Map<String, dynamic> json) {
    return CharacterResponseModel(
      results:
          json['results'] != null
              ? (json['results'] as List)
                  .map((e) => CharacterModel.fromJson(e))
                  .toList()
              : [],
      info: InfoModel.fromJson(json['info'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'results': results.map((result) => result.toJson()).toList(),
      'info': info.toJson(),
    };
  }
}
