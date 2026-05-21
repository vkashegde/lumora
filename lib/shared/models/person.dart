import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lumora/core/config/app_config.dart';
import 'package:lumora/shared/models/media_item.dart';

part 'person.freezed.dart';
part 'person.g.dart';

@freezed
abstract class Person with _$Person {
  const factory Person({
    required int id,
    required String name,
    @JsonKey(name: 'profile_path') String? profilePath,
    String? biography,
    String? birthday,
    @JsonKey(name: 'place_of_birth') String? placeOfBirth,
    @Default(0.0) double popularity,
    @JsonKey(name: 'also_known_as')
    @Default([])
    List<String> alsoKnownAs,
    String? homepage,
    @Default(0) int gender,
    @JsonKey(name: 'known_for') @Default([]) List<PersonCredit> knownFor,
  }) = _Person;

  factory Person.fromJson(Map<String, dynamic> json) => _$PersonFromJson(json);

  const Person._();

  String get profileUrl => profilePath != null
      ? '${AppConfig.tmdbImageBaseUrl}/w500$profilePath'
      : '';
}

@freezed
abstract class PersonCredit with _$PersonCredit {
  const factory PersonCredit({
    required int id,
    required String title,
    @JsonKey(name: 'poster_path') String? posterPath,
    String? character,
    @JsonKey(name: 'release_date') String? releaseDate,
    @JsonKey(name: 'media_type')
    @Default(MediaType.movie)
    MediaType mediaType,
  }) = _PersonCredit;

  factory PersonCredit.fromJson(Map<String, dynamic> json) =>
      _$PersonCreditFromJson(json);
}
