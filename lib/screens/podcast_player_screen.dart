import 'package:flutter/material.dart';
import '../widgets/expanded_player.dart';

class PodcastPlayerScreen extends StatelessWidget {
  final ScrollController? scrollController;

  const PodcastPlayerScreen({
    super.key,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return ExpandedPlayer(
      scrollController: scrollController,
    );
  }
}
