// home_screen.dart
// Task 5 & 7 – Events Listing Screen with Search Functionality
// Displays all events with search by name or location.

import 'package:flutter/material.dart';
import '../models/volunteer.dart';
import '../services/api_service.dart';
import '../widgets/event_card.dart';
import '../widgets/loading_widget.dart' as lw;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<Event> _allEvents = [];
  List<Event> _filteredEvents = [];
  List<String> _registeredEventIds = [];
  Volunteer? _volunteer;

  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final results = await Future.wait([
        _apiService.fetchEvents(),
        _apiService.loadRegisteredEventIds(),
        _apiService.loadVolunteerProfile(),
      ]);

      if (mounted) {
        setState(() {
          _allEvents = results[0] as List<Event>;
          _filteredEvents = List.from(_allEvents);
          _registeredEventIds = results[1] as List<String>;
          _volunteer = results[2] as Volunteer?;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  // Task 7 – Search & filter logic
  void _onSearchChanged(String query) {
    setState(() {
      if (query.trim().isEmpty) {
        _filteredEvents = List.from(_allEvents);
      } else {
        final lower = query.toLowerCase();
        _filteredEvents = _allEvents.where((e) {
          return e.name.toLowerCase().contains(lower) ||
              e.location.toLowerCase().contains(lower);
        }).toList();
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        title: const Text(
          'Volunteer Events',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profile',
            onPressed: () =>
                Navigator.pushNamed(context, '/profile').then((_) => _loadData()),
          ),
        ],
      ),
      body: Column(
        children: [
          // Greeting banner
          if (_volunteer != null)
            Container(
              width: double.infinity,
              color: const Color(0xFF388E3C),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                'Hello, ${_volunteer!.fullName.split(' ').first}! 👋',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),

          // Search bar
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search by event name or location...',
                prefixIcon:
                    const Icon(Icons.search, color: Color(0xFF2E7D32)),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(
                      color: Color(0xFFDDDDDD), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(
                      color: Color(0xFF2E7D32), width: 2),
                ),
              ),
            ),
          ),

          // Event count
          if (!_isLoading && !_hasError)
            Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${_filteredEvents.length} event${_filteredEvents.length == 1 ? '' : 's'} found',
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF757575)),
                ),
              ),
            ),

          // Content
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const lw.LoadingWidget(message: 'Fetching events...');
    }

    if (_hasError) {
      return lw.ErrorWidget(
        message: 'Unable to load events.\nPlease try again.',
        onRetry: _loadData,
      );
    }

    if (_filteredEvents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              _searchController.text.isEmpty
                  ? 'No events available'
                  : 'No events match your search',
              style: const TextStyle(fontSize: 16, color: Color(0xFF757575)),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF2E7D32),
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: _filteredEvents.length,
        itemBuilder: (context, index) {
          final event = _filteredEvents[index];
          return EventCard(
            event: event,
            isRegistered: _registeredEventIds.contains(event.id),
            onTap: () {
              Navigator.pushNamed(
                context,
                '/event-details',
                arguments: {
                  'event': event,
                  'registeredIds': _registeredEventIds,
                },
              ).then((_) => _loadData());
            },
          );
        },
      ),
    );
  }
}
