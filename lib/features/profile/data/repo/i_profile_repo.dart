import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:thuta_learn/core/core.dart';
import 'package:thuta_learn/features/profile/profile.dart';

@Injectable(as: ProfileRepo)
class IProfileRepo implements ProfileRepo {
  final ProfileClient client;

  IProfileRepo({
    required this.client,
  });

  @override
  Future<ProfileModel?> getCachedProfile() {
    return ProfileCacheBox.read();
  }

  @override
  Future<Either<Failure, ProfileResponse>> getProfile() {
    return _request(() async {
      final response = await client.getProfile();
      await ProfileCacheBox.save(response.data);
      return response;
    });
  }

  @override
  Future<Either<Failure, UpdateProfileResponse>> updateProfile({
    required String name,
    required String email,
    String? photoPath,
  }) {
    return _request(() async {
      final response = await client.updateProfile(
        name: name,
        email: email,
        photoPath: photoPath,
      );

      await ProfileCacheBox.save(response.data);
      return response;
    });
  }

  @override
  Future<Either<Failure, ChangePasswordResponse>> changePassword(
    ChangePasswordRequest request,
  ) {
    return _request(() => client.changePassword(request));
  }

  @override
  Future<Either<Failure, FeedbackResponse>> submitFeedback({
    required String message,
  }) {
    return _request(() => client.submitFeedback(message: message));
  }

  Future<Either<Failure, T>> _request<T>(
    Future<T> Function() request,
  ) async {
    try {
      final response = await request();
      return Right(response);
    } on DioException catch (error) {
      if (checkConnectionFailure(error)) {
        return Left(ConnectionFailure());
      }

      return Left(ServerFailure(e: getApiErrorMessage(error)));
    } catch (error) {
      return Left(ServerFailure(e: error.toString()));
    }
  }
}
