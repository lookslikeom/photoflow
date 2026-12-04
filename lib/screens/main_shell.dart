import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/preferences.dart';
import '../widgets/photo_grid.dart';
import 'browse_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.user,
    required this.auth,
    required this.preferences,
    required this.theme,
  });

  final User user;
  final FirebaseAuth auth;
  final SharedPreferences preferences;
  final ThemePreference theme;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  static const _titles = ['Home', 'Search', 'Saved', 'Profile'];
  late final _saved = SavedPhotos(widget.preferences, widget.user.uid);
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: 1,
  );
  int _tab = 0;

  void _select(int index) {
    if (index == _tab) return;
    FocusScope.of(context).unfocus();
    setState(() => _tab = index);
    _animation.forward(from: 0.55);
  }

  Future<void> _logout() async {
    try {
      await widget.auth.signOut();
    } on FirebaseAuthException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not log out. Try again.')),
        );
      }
    }
  }

  Future<void> _openPexels() async {
    if (!await launchUrl(
          Uri.https('www.pexels.com'),
          mode: LaunchMode.externalApplication,
        ) &&
        mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open Pexels.')));
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    _saved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'PhotoFlow' : _titles[_tab]),
        actions: [
          if (_tab < 2)
            TextButton(
              onPressed: _openPexels,
              child: const Text('Photos by Pexels'),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: FadeTransition(
          opacity: _animation,
          child: IndexedStack(
            index: _tab,
            sizing: StackFit.expand,
            children: [
              BrowseScreen(saved: _saved),
              BrowseScreen(saved: _saved, search: true),
              ListenableBuilder(
                listenable: _saved,
                builder: (context, _) {
                  final photos = _saved.photos;
                  return photos.isEmpty
                      ? const Center(
                          child: Text('Photos you save will appear here.'),
                        )
                      : PhotoGrid(photos: photos, saved: _saved);
                },
              ),
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    widget.user.email ?? '',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  ListenableBuilder(
                    listenable: _saved,
                    builder: (context, _) =>
                        Text('Saved photos: ${_saved.photos.length}'),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder(
                    valueListenable: widget.theme,
                    builder: (context, mode, _) => SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('System'),
                        ),
                      ],
                      selected: {mode},
                      onSelectionChanged: (modes) async {
                        try {
                          await widget.theme.select(modes.single);
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Could not save your theme preference.',
                                ),
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 28),
                  OutlinedButton(
                    onPressed: _logout,
                    child: const Text('Log out'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
