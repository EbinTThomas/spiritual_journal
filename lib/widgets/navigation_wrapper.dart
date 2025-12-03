import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/mini_player.dart';
import '../bloc/playback/playback_bloc.dart';
import '../models/podcast_model.dart';
import '../services/podcast_service.dart';
import 'package:go_router/go_router.dart';
import '../screens/podcast_player_screen.dart';

class NavigationWrapper extends StatefulWidget {
  final Widget child;

  const NavigationWrapper({
    super.key,
    required this.child,
  });

  @override
  State<NavigationWrapper> createState() => _NavigationWrapperState();
}

class _NavigationWrapperState extends State<NavigationWrapper> {
  PodcastData? _podcastData;

  @override
  void initState() {
    super.initState();
    _loadPodcastData();
  }

  Future<void> _loadPodcastData() async {
    try {
      final data = await PodcastService.loadPodcastData();
      setState(() {
        _podcastData = data;
      });
    } catch (e) {
      print('Error loading podcast data: $e');
    }
  }

  void _showPlayerBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      builder: (context) => BlocProvider.value(
        value: context.read<PlaybackBloc>(),
        child: DraggableScrollableSheet(
          initialChildSize: 0.95,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) => PodcastPlayerScreen(
            scrollController: scrollController,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final podcast = _podcastData?.podcast;

    return Scaffold(
      body: Stack(
        children: [
          // Main content
          widget.child,
          // Bottom Navigation Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border(
                  top: BorderSide(color: Colors.grey[800]!, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(
                    icon: CupertinoIcons.house_fill,
                    label: 'Home',
                    isSelected: false,
                    onTap: () => context.go('/home'),
                  ),
                  _buildNavItem(
                    icon: CupertinoIcons.search,
                    label: 'Search',
                    isSelected: false,
                    onTap: () {},
                  ),
                  _buildNavItem(
                    icon: CupertinoIcons.music_note_list,
                    label: 'Your Library',
                    isSelected: false,
                    onTap: () {},
                  ),
                  _buildNavItem(
                    icon: CupertinoIcons.star_fill,
                    label: 'Premium',
                    isSelected: false,
                    onTap: () {},
                  ),
                  _buildNavItem(
                    icon: CupertinoIcons.add,
                    label: 'Create',
                    isSelected: false,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
          // Mini Player (always visible, above the nav bar)
          Positioned(
            left: 0,
            right: 0,
            bottom: 70, // Height of the bottom nav bar
            child: MiniPlayer(
              podcastTitle: podcast?.title ?? 'The Bible in a Year - Malayalam',
              onTap: () => _showPlayerBottomSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? Colors.white : Colors.grey[600],
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[600],
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

