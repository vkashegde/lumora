import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lumora/shared/models/media_item.dart';

part 'paginated_media.freezed.dart';
part 'paginated_media.g.dart';

@freezed
abstract class PaginatedMedia with _$PaginatedMedia {
  const factory PaginatedMedia({
    @Default(1) int page,
    @Default([]) List<MediaItem> results,
    @JsonKey(name: 'total_pages') @Default(0) int totalPages,
    @JsonKey(name: 'total_results') @Default(0) int totalResults,
  }) = _PaginatedMedia;

  factory PaginatedMedia.fromJson(Map<String, dynamic> json) =>
      _$PaginatedMediaFromJson(json);
}
