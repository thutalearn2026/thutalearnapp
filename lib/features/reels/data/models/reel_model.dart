import 'package:thuta_learn/features/reels/domain/entities/reel_item.dart';

class ReelMp4FileModel {
  final String? quality;
  final int? width;
  final int? height;
  final String link;

  const ReelMp4FileModel({
    this.quality,
    this.width,
    this.height,
    required this.link,
  });

  factory ReelMp4FileModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ReelMp4FileModel(
      quality: json['quality']?.toString(),
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      link: json['link']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'quality': quality,
      'width': width,
      'height': height,
      'link': link,
    };
  }
}

class ReelModel {
  final String id;
  final String name;
  final String? vimeoId;
  final String? playerUrl;
  final String? hlsUrl;
  final List<ReelMp4FileModel> mp4Files;
  final int rank;
  final String? createdAt;
  final String? updatedAt;

  const ReelModel({
    required this.id,
    required this.name,
    this.vimeoId,
    this.playerUrl,
    this.hlsUrl,
    this.mp4Files = const [],
    this.rank = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory ReelModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawMp4Files = json['mp4_files'];

    return ReelModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      vimeoId: json['vimeo_id']?.toString(),
      playerUrl: json['player_url']?.toString(),
      hlsUrl: json['hls_url']?.toString(),
      mp4Files: rawMp4Files is List
          ? rawMp4Files
                .whereType<Map>()
                .map(
                  (file) => ReelMp4FileModel.fromJson(
                    Map<String, dynamic>.from(file),
                  ),
                )
                .toList(growable: false)
          : const [],
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'vimeo_id': vimeoId,
      'player_url': playerUrl,
      'hls_url': hlsUrl,
      'mp4_files': mp4Files.map((file) => file.toJson()).toList(),
      'rank': rank,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  List<String> get playbackUrls {
    final urls = <String>[];
    final addedUrls = <String>{};

    void addUrl(String? rawUrl) {
      final value = rawUrl?.trim();

      if (value == null || value.isEmpty) {
        return;
      }

      final uri = Uri.tryParse(value);

      if (uri == null ||
          !(uri.scheme == 'http' || uri.scheme == 'https') ||
          uri.host.isEmpty ||
          !addedUrls.add(uri.toString())) {
        return;
      }

      urls.add(uri.toString());
    }

    addUrl(hlsUrl);

    final playableMp4Files =
        mp4Files.where((file) => file.link.trim().isNotEmpty).toList()
          ..sort((first, second) {
            final firstPixels = (first.width ?? 0) * (first.height ?? 0);
            final secondPixels = (second.width ?? 0) * (second.height ?? 0);

            return secondPixels.compareTo(firstPixels);
          });

    for (final file in playableMp4Files) {
      addUrl(file.link);
    }

    return urls;
  }

  String? get playbackUrl {
    return playbackUrls.isEmpty ? null : playbackUrls.first;
  }

  ReelItem? toEntity() {
    final urls = playbackUrls;
    final reelId = id.trim();

    if (reelId.isEmpty || urls.isEmpty) {
      return null;
    }

    return ReelItem(
      id: reelId,
      title: name.trim().isEmpty ? 'Thai Learning Reel' : name.trim(),
      videoUrl: urls.first,
      fallbackVideoUrls: urls.skip(1).toList(growable: false),
    );
  }
}

class ReelsResponse {
  final List<ReelModel> data;

  const ReelsResponse({
    required this.data,
  });

  factory ReelsResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawData = json['data'];

    return ReelsResponse(
      data: rawData is List
          ? rawData
                .whereType<Map>()
                .map(
                  (reel) => ReelModel.fromJson(
                    Map<String, dynamic>.from(reel),
                  ),
                )
                .toList(growable: false)
          : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((reel) => reel.toJson()).toList(),
    };
  }
}
