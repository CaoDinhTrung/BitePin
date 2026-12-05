import 'package:equatable/equatable.dart';

import 'discovery_post_entity.dart';

class DiscoveryFeed extends Equatable {
  const DiscoveryFeed({required this.posts, required this.nextCursor});

  final List<DiscoveryPost> posts;
  final String? nextCursor;

  @override
  List<Object?> get props => <Object?>[posts, nextCursor];
}
