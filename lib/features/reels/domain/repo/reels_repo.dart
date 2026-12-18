import 'package:dartz/dartz.dart';
import 'package:thuta_learn/core/core.dart';
import 'package:thuta_learn/features/reels/data/models/reel_model.dart';

abstract class ReelsRepo {
  Future<Either<Failure, ReelsResponse>> getReels();
}
