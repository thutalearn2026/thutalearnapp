import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:thuta_learn/core/core.dart';
import 'package:thuta_learn/features/reels/reels.dart';

@Injectable()
class ReelsUseCase {
  final ReelsRepo reelsRepo;

  ReelsUseCase({
    required this.reelsRepo,
  });

  Future<Either<Failure, ReelsResponse>> getReels() {
    return reelsRepo.getReels();
  }
}
