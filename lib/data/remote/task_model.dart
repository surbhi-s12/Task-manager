import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_model.freezed.dart';
part 'task_model.g.dart';

@freezed
class TaskDto with _$TaskDto {
  const factory TaskDto({
    required int id,
    required String title,
    required bool completed,
  }) = _Task;

  factory TaskDto.fromJson(Map<String, dynamic> json) =>
      _$TaskDtoFromJson(json);
}
