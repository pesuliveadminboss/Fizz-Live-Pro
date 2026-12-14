import 'package:flutter/material.dart';
import 'hot_tab_grid_screen.dart';
import 'country_search_filter_helper.dart';
import '../block5_live_streaming/live_tab_screen.dart';
import '../block5_live_streaming/live_streamer_model.dart';
import '../block5_live_streaming/live_streamer_grid_card.dart';
import '../block6_party_room/party_room_hub.dart';
import '../block8_match_tab/match_screen.dart';
import '../block12_me_profile/settings_hub_store.dart';

class HotAndLiveContainerTab extends StatefulWidget {
  const HotAndLiveContainerTab({super.key});

  @override
  State<HotAndLiveContainerTab> createState() => _HotAndLiveContainerTabState();
}

class _HotAndLiveContainerTabState extends State<HotAndLiveContainerTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCountry = 'All';
  String _searchQuery = '';
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final SettingsHubStore _hub = SettingsHubStore.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _hub.stateRevision.addListener(_onHubUpdated);
  }

  @override
  void dispose() {
    _hub.stateRevision.removeListener(_onHubUpdated);
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onHubUpdated() {
    if (mounted) {
      setState(() {});
    }
  }

  void _openCountryFilter() async {
    final result = await CountrySearchFilterHelper.showCountryFilterDialog(
      context,
      _selectedCountry,
    );
    if (result != null && result.toString().isNotEmpty) {
      setState(() {
        _selectedCountry = result.toString();
      });
      _hub.triggerAlertFeedback(playSound: true, vibrate: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Country filtered by: $_selectedCountry'),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    }
  }

  List _filteredStreamers() {
    final sourceList = LiveStreamer.dummyStreamers;
    final List matched = [];
    for (var i = 0; i < sourceList.length; i++) {
      final streamer = sourceList[i];
      final idStr = '${streamer.id}';
      final nameStr = '${streamer.name}';

      if (_hub.isUserBlocked(idStr) || _hub.isUserBlocked(nameStr)) {
        continue;
      }

      final nameLower = nameStr.toLowerCase();
      final bioLower = '${streamer.bio}'.toLowerCase();
      final categoryLower = '${streamer.category}'.toLowerCase();
      final countryLower = _selectedCountry.toLowerCase();

      final matchesSearch =
          _searchQuery.isEmpty || nameLower.contains(_searchQuery);
      final matchesCountry = _selectedCountry == 'All' ||
          bioLower.contains(countryLower) ||
          categoryLower == countryLower;

      if (matchesSearch && matchesCountry) {
        matched.add(streamer);
      }
    }
    return matched;
  }

  @override
  Widget build(BuildContext context) {
    final searchedStreamers = _filteredStreamers();
    final showSearchResults = _isSearching && _searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF121026),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121026),
        elevation: 0,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Search streamer name...',
                  hintStyle: TextStyle(color: Colors.white60),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase().trim();
                  });
                },
              )
            : TabBar(
                controller: _tabController,
                isScrollable: false,
                indicatorColor: Colors.pinkAccent,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                tabs: const [
                  Tab(text: 'Hot'),
                  Tab(text: 'Live'),
                  Tab(text: 'Party'),
                  Tab(text: 'Match'),
                ],
              ),
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchQuery = '';
                  _searchController.clear();
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.public, color: Colors.white),
            onPressed: _openCountryFilter,
          ),
        ],
      ),
      body: showSearchResults
          ? Padding(
              padding: const EdgeInsets.all(8.0),
              child: searchedStreamers.isEmpty
                  ? const Center(
                      child: Text(
                        'No streamers found',
                        style: TextStyle(color: Colors.white60),
                      ),
                    )
                  : GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: searchedStreamers.length,
                      itemBuilder: (context, index) {
                        return LiveStreamerGridCard(
                          streamer: searchedStreamers[index] as LiveStreamer,
                        );
                      },
                    ),
            )
          : TabBarView(
              controller: _tabController,
              children: const [
                HotTabGridScreen(),
                LiveTabScreen(),
                PartyRoomHub(),
                MatchScreen(),
              ],
            ),
    );
  }
}
