import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';
import '../services/favorites_store.dart';
import 'favorites_page.dart';
import 'home_page.dart';

class ExplorerShell extends StatefulWidget {
  const ExplorerShell({super.key, this.apiService, this.preferences});

  final ApiService? apiService;
  final SharedPreferencesAsync? preferences;

  @override
  State<ExplorerShell> createState() => _ExplorerShellState();
}

class _ExplorerShellState extends State<ExplorerShell> {
  late final ApiService _api;
  late final FavoritesStore _favorites;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? ApiService();
    _favorites = FavoritesStore(preferences: widget.preferences)..load();
  }

  @override
  void dispose() {
    _favorites.dispose();
    if (widget.apiService == null) _api.close();
    super.dispose();
  }

  void _selectTab(int tab) {
    if (_tab == tab) return;
    FocusScope.of(context).unfocus();
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomePage(apiService: _api, favorites: _favorites),
          FavoritesPage(
            apiService: _api,
            favorites: _favorites,
            onBrowseCatalog: () => _selectTab(0),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorit',
          ),
        ],
      ),
    );
  }
}
