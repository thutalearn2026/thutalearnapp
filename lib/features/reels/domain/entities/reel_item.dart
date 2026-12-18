class ReelItem {
  final String id;
  final String title;
  final String videoUrl;
  final List<String> fallbackVideoUrls;
  final String? thumbnailUrl;

  const ReelItem({
    required this.id,
    required this.title,
    required this.videoUrl,
    this.fallbackVideoUrls = const [],
    this.thumbnailUrl,
  });

  List<String> get playbackUrls {
    return [
      videoUrl,
      ...fallbackVideoUrls,
    ];
  }
}
