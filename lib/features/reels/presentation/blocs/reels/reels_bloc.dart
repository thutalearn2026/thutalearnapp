import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:thuta_learn/core/core.dart';
import 'package:thuta_learn/features/reels/reels.dart';

part 'reels_event.dart';
part 'reels_state.dart';

@Injectable()
class ReelsBloc extends Bloc<ReelsEvent, ReelsState> {
  final ReelsUseCase reelsUseCase;

  ReelsBloc({
    required this.reelsUseCase,
  }) : super(const ReelsState()) {
    on<OnGetReels>(_onGetReels);
  }

  Future<void> _onGetReels(
    OnGetReels event,
    Emitter<ReelsState> emit,
  ) async {
    if (state.status == ReelsStatus.loading) {
      return;
    }

    emit(
      ReelsState(
        status: ReelsStatus.loading,
        reels: state.reels,
      ),
    );

    final result = await reelsUseCase.getReels();

    result.fold(
      (failure) {
        emit(
          ReelsState(
            status: ReelsStatus.failure,
            reels: state.reels,
            message: _failureMessage(failure),
          ),
        );
      },
      (response) {
        final models = [...response.data]
          ..sort(
            (first, second) => first.rank.compareTo(second.rank),
          );

        final reels = models
            .map((model) => model.toEntity())
            .whereType<ReelItem>()
            .toList(growable: false);

        emit(
          ReelsState(
            status: ReelsStatus.success,
            reels: reels,
          ),
        );
      },
    );
  }

  String _failureMessage(Failure failure) {
    if (failure is ConnectionFailure) {
      return 'Please check your internet connection and try again.';
    }

    final message = failure.e?.toString().trim();

    if (message == null || message.isEmpty) {
      return 'Unable to load reels. Please try again.';
    }

    return message;
  }
}
