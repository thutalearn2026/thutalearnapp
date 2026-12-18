import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:thuta_learn/core/core.dart';
import 'package:thuta_learn/features/reels/reels.dart';

@Injectable(as: ReelsRepo)
class IReelsRepo implements ReelsRepo {
  final ReelsClient client;

  IReelsRepo({
    required this.client,
  });

  @override
  Future<Either<Failure, ReelsResponse>> getReels() async {
    try {
      final response = await client.getReels();

      return Right(response);
    } on DioException catch (error) {
      if (checkConnectionFailure(error)) {
        return Left(ConnectionFailure());
      }

      return Left(
        ServerFailure(
          e: getApiErrorMessage(error),
        ),
      );
    } catch (error) {
      return Left(
        ServerFailure(
          e: error.toString(),
        ),
      );
    }
  }
}
