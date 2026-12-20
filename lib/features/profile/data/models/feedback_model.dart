import 'package:json_annotation/json_annotation.dart';

part 'feedback_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class FeedbackModel {
  final String id;
  final String userId;
  final String message;
  final String status;
  final String statusLabel;
  final String createdAt;
  final String updatedAt;

  const FeedbackModel({
    required this.id,
    required this.userId,
    required this.message,
    required this.status,
    required this.statusLabel,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) =>
      _$FeedbackModelFromJson(json);

  Map<String, dynamic> toJson() => _$FeedbackModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class FeedbackResponse {
  final FeedbackModel data;

  const FeedbackResponse({required this.data});

  factory FeedbackResponse.fromJson(Map<String, dynamic> json) =>
      _$FeedbackResponseFromJson(json);

  Map<String, dynamic> toJson() => _$FeedbackResponseToJson(this);
}