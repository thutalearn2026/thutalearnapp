import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:thuta_learn/core/errors/failure.dart';
import 'package:thuta_learn/features/profile/domain/usecases/profile_usecase.dart';

part 'feedback_event.dart';
part 'feedback_state.dart';

@Injectable()
class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  final ProfileUseCase profileUseCase;

  FeedbackBloc({
    required this.profileUseCase,
  }) : super(const FeedbackState()) {
    on<OnSubmitFeedback>(_onSubmitFeedback);
  }

  Future<void> _onSubmitFeedback(
    OnSubmitFeedback event,
    Emitter<FeedbackState> emit,
  ) async {
    if (state.isSubmitting) return;

    final message = event.message.trim();

    if (message.isEmpty) {
      emit(
        const FeedbackState(
          status: FeedbackStatus.failure,
          errorMessage: 'Please enter your feedback.',
        ),
      );
      return;
    }

    emit(const FeedbackState(status: FeedbackStatus.loading));

    final result = await profileUseCase.submitFeedback(message: message);

    result.fold(
      (failure) {
        emit(
          FeedbackState(
            status: FeedbackStatus.failure,
            errorMessage: _errorMessage(failure),
          ),
        );
      },
      (_) {
        emit(const FeedbackState(status: FeedbackStatus.success));
      },
    );
  }

  String _errorMessage(Failure failure) {
    if (failure is ConnectionFailure) {
      return 'Please check your internet connection and try again.';
    }

    final message = failure.e?.toString().trim();

    if (message == null || message.isEmpty) {
      return 'Unable to submit feedback. Please try again.';
    }

    return message;
  }
}
