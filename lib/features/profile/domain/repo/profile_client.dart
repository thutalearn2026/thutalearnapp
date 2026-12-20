import 'package:thuta_learn/features/profile/data/models/models.dart';

abstract class ProfileClient {
  Future<ProfileResponse> getProfile();

  Future<UpdateProfileResponse> updateProfile({
    required String name,
    required String email,
    String? photoPath,
  });

  Future<ChangePasswordResponse> changePassword(
      ChangePasswordRequest request,
      );

  Future<FeedbackResponse> submitFeedback({
    required String message,
  });
}