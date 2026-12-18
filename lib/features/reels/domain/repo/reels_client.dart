import 'package:thuta_learn/features/reels/data/models/reel_model.dart';

abstract class ReelsClient {
  Future<ReelsResponse> getReels();
}
