import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:thuta_learn/core/core.dart';
import 'package:thuta_learn/features/reels/reels.dart';

@Injectable(as: ReelsClient)
class IReelsClient implements ReelsClient {
  final RestClient client;

  IReelsClient({
    required Dio dio,
    required IConfig config,
  }) : client = RestClient(
         dio,
         baseUrl: config.baseUrl,
       );

  @override
  Future<ReelsResponse> getReels() {
    return client.getReels();
  }
}
