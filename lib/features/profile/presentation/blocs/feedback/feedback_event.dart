part of 'feedback_bloc.dart';

sealed class FeedbackEvent {
  const FeedbackEvent();
}

final class OnSubmitFeedback extends FeedbackEvent {
  final String message;

  const OnSubmitFeedback({
    required this.message,
  });
}