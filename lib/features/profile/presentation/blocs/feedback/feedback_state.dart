part of 'feedback_bloc.dart';

enum FeedbackStatus {
  initial,
  loading,
  success,
  failure,
}

class FeedbackState {
  final FeedbackStatus status;
  final String? errorMessage;

  const FeedbackState({
    this.status = FeedbackStatus.initial,
    this.errorMessage,
  });

  bool get isSubmitting => status == FeedbackStatus.loading;
}