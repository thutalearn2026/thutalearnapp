part of 'reels_bloc.dart';

enum ReelsStatus {
  initial,
  loading,
  success,
  failure,
}

class ReelsState {
  final ReelsStatus status;
  final List<ReelItem> reels;
  final String? message;

  const ReelsState({
    this.status = ReelsStatus.initial,
    this.reels = const [],
    this.message,
  });
}
