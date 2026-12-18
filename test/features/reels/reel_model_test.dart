import 'package:flutter_test/flutter_test.dart';
import 'package:thuta_learn/features/reels/reels.dart';

void main() {
  group('ReelModel', () {
    test('prefers HLS playback when the API provides it', () {
      final model = ReelModel.fromJson({
        'id': 'reel-1',
        'name': 'Example Reel',
        'hls_url': 'https://example.com/video.m3u8',
        'mp4_files': [
          {
            'width': 640,
            'height': 360,
            'link': 'https://example.com/video-360.mp4',
          },
        ],
        'rank': 1,
      });

      expect(model.playbackUrl, 'https://example.com/video.m3u8');
      expect(model.toEntity()?.videoUrl, 'https://example.com/video.m3u8');
      expect(
        model.toEntity()?.fallbackVideoUrls,
        ['https://example.com/video-360.mp4'],
      );
    });

    test('falls back to the highest-resolution playable MP4', () {
      final model = ReelModel.fromJson({
        'id': 'reel-2',
        'name': 'MP4 Reel',
        'hls_url': null,
        'mp4_files': [
          {
            'width': 426,
            'height': 240,
            'link': 'https://example.com/video-240.mp4',
          },
          {
            'width': 1280,
            'height': 720,
            'link': 'https://example.com/video-720.mp4',
          },
          {
            'width': 640,
            'height': 360,
            'link': '',
          },
        ],
      });

      expect(model.playbackUrl, 'https://example.com/video-720.mp4');
      expect(
        model.playbackUrls,
        [
          'https://example.com/video-720.mp4',
          'https://example.com/video-240.mp4',
        ],
      );
    });

    test('does not create an entity without a playable URL', () {
      final model = ReelModel.fromJson({
        'id': 'reel-3',
        'name': 'Unavailable Reel',
        'mp4_files': const [],
      });

      expect(model.playbackUrl, isNull);
      expect(model.toEntity(), isNull);
    });
  });
}
