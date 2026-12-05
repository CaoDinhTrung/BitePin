import 'package:equatable/equatable.dart';

enum MediaKind { image, video }

enum MediaProvider { cloudflareR2, cloudinary }

class MediaAttachment extends Equatable {
  const MediaAttachment({
    required this.url,
    required this.kind,
    required this.provider,
  }) : assert(
         (kind == MediaKind.image && provider == MediaProvider.cloudflareR2) ||
             (kind == MediaKind.video && provider == MediaProvider.cloudinary),
       );

  factory MediaAttachment.image(String url) => MediaAttachment(
    url: url,
    kind: MediaKind.image,
    provider: MediaProvider.cloudflareR2,
  );

  factory MediaAttachment.video(String url) => MediaAttachment(
    url: url,
    kind: MediaKind.video,
    provider: MediaProvider.cloudinary,
  );

  final String url;
  final MediaKind kind;
  final MediaProvider provider;

  @override
  List<Object?> get props => <Object?>[url, kind, provider];
}
