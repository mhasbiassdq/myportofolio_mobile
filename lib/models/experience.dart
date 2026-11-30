import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

String _formatDateOnly(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String? _formatNullableDateOnly(DateTime? date) =>
    date == null ? null : _formatDateOnly(date);

/// Model data Experience yang diselaraskan dengan ExperienceSerializer pada DRF.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    this.id,
    required this.title,
    required this.description,
    this.category = 'full-time',
    this.thumbnail = '',
    required this.startedAt,
    this.endedAt,
    this.isOngoing = false,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  final String title;
  final String description;

  @JsonKey(defaultValue: 'full-time')
  final String category;

  @JsonKey(defaultValue: '')
  final String thumbnail;

  @JsonKey(toJson: _formatDateOnly)
  final DateTime startedAt;

  @JsonKey(toJson: _formatNullableDateOnly, includeIfNull: false)
  final DateTime? endedAt;

  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isOngoing;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
