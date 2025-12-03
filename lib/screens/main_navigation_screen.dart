import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'podcast_list_screen.dart';
import 'podcast_player_screen.dart';
import 'search_screen.dart';
import 'library_screen.dart';
import 'premium_screen.dart';
import 'create_screen.dart';
import '../widgets/mini_player.dart';
import '../bloc/playback/playback_bloc.dart';
import '../models/podcast_model.dart';
import '../services/podcast_service.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late PersistentTabController _controller;
  PodcastData? _podcastData;

  @override
  void initState() {
    super.initState();
    _controller = PersistentTabController(initialIndex: 0);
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

  @override
  Widget build(BuildContext context) {
    final podcast = _podcastData?.podcast;

    return Scaffold(
      body: Stack(
        children: [
          PersistentTabView(
            context,
            controller: _controller,
            screens: _buildScreens(),
            items: _navBarsItems(),
            backgroundColor: const Color(0xFF1A1A1A),
            handleAndroidBackButtonPress: true,
            resizeToAvoidBottomInset: true,
            stateManagement: true,
            hideNavigationBarWhenKeyboardAppears: true,
            decoration: NavBarDecoration(
              borderRadius: BorderRadius.circular(0),
              colorBehindNavBar: const Color(0xFF1A1A1A),
            ),
            navBarStyle: NavBarStyle.style1,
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

  List<Widget> _buildScreens() {
    return [
      const PodcastListScreen(),
      const SearchScreen(),
      const LibraryScreen(),
      const PremiumScreen(),
      const CreateScreen(),
    ];
  }

  List<PersistentBottomNavBarItem> _navBarsItems() {
    return [
      PersistentBottomNavBarItem(
        icon: const Icon(CupertinoIcons.house_fill),
        title: "Home",
        activeColorPrimary: Colors.white,
        inactiveColorPrimary: Colors.grey[600]!,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(CupertinoIcons.search),
        title: "Search",
        activeColorPrimary: Colors.white,
        inactiveColorPrimary: Colors.grey[600]!,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(CupertinoIcons.music_note_list),
        title: "Your Library",
        activeColorPrimary: Colors.white,
        inactiveColorPrimary: Colors.grey[600]!,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(CupertinoIcons.star_fill),
        title: "Premium",
        activeColorPrimary: Colors.white,
        inactiveColorPrimary: Colors.grey[600]!,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(CupertinoIcons.add),
        title: "Create",
        activeColorPrimary: Colors.white,
        inactiveColorPrimary: Colors.grey[600]!,
      ),
    ];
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
          builder: (context, scrollController) =>
              PodcastPlayerScreen(scrollController: scrollController),
        ),
      ),
    );
  }
}
