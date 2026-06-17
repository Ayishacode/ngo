// api_service.dart
// Handles all API interactions and local data persistence via SharedPreferences.

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/volunteer.dart';
import '../config/app_config.dart';

class ApiService {
  // ─────────────────────────────────────────────
  // Mock event data (simulates a REST API response)
  // ─────────────────────────────────────────────
  static List<Event> _mockEvents() {
    return [
      Event(
        id: '1',
        name: 'Community Tree Planting',
        description:
            'Join us for a city-wide tree planting initiative. Help green the '
            'environment and create a better future for our community.',
        ngoName: 'Green Earth NGO',
        location: 'Central Park, Colombo',
        dateTime: DateTime(2026, 7, 15, 8, 0),
        availableSlots: 30,
        volunteerRequirements:
            'No special skills required. Wear comfortable clothes and bring water.',
      ),
      Event(
        id: '2',
        name: 'Food Bank Drive',
        description:
            'Help us collect and distribute food packages to underprivileged '
            'families across the city.',
        ngoName: 'Feed the Nation',
        location: 'Town Hall, Kandy',
        dateTime: DateTime(2026, 7, 22, 9, 0),
        availableSlots: 20,
        volunteerRequirements:
            'Ability to lift boxes up to 10 kg. Driving license is a plus.',
      ),
      Event(
        id: '3',
        name: 'Beach Cleanup Campaign',
        description:
            'Protect marine life by joining our coastal cleanup drive. '
            'All cleaning equipment will be provided.',
        ngoName: 'Ocean Guardians',
        location: 'Mount Lavinia Beach, Colombo',
        dateTime: DateTime(2026, 8, 5, 7, 0),
        availableSlots: 50,
        volunteerRequirements: 'Comfortable with outdoor activities.',
      ),
      Event(
        id: '4',
        name: 'Senior Citizen Care Day',
        description:
            'Spend a day with elderly residents at the care home, providing '
            'companionship and assisting with activities.',
        ngoName: 'Care & Compassion',
        location: 'Sunrise Care Home, Galle',
        dateTime: DateTime(2026, 8, 12, 10, 0),
        availableSlots: 15,
        volunteerRequirements:
            'Patience and empathy required. Medical background is a bonus.',
      ),
      Event(
        id: '5',
        name: 'Children Literacy Workshop',
        description:
            'Teach reading and writing to underprivileged children aged 6–12. '
            'Training materials provided.',
        ngoName: 'Bright Futures',
        location: 'Community Centre, Jaffna',
        dateTime: DateTime(2026, 8, 20, 9, 30),
        availableSlots: 10,
        volunteerRequirements:
            'Teaching experience preferred. Fluency in Tamil is a plus.',
      ),
      Event(
        id: '6',
        name: 'Blood Donation Camp',
        description:
            'Coordinate and assist at our quarterly blood donation camp. '
            'Volunteers help with registration and donor support.',
        ngoName: 'LifeLine Sri Lanka',
        location: 'National Hospital, Colombo',
        dateTime: DateTime(2026, 9, 1, 8, 0),
        availableSlots: 25,
        volunteerRequirements:
            'Basic first-aid knowledge helpful. Must be over 18.',
      ),
    ];
  }

  // ─────────────────────────────────────────────
  // Fetch all events (simulates API call)
  // ─────────────────────────────────────────────

  /// Returns a list of all events. Simulates a 1-second network delay.
  Future<List<Event>> fetchEvents() async {
    // Simulate network latency
    await Future.delayed(const Duration(seconds: 1));
    return _mockEvents();
  }

  /// Search events by name or location (case-insensitive).
  Future<List<Event>> searchEvents(String query) async {
    final events = await fetchEvents();
    if (query.trim().isEmpty) return events;
    final lower = query.toLowerCase();
    return events.where((e) {
      return e.name.toLowerCase().contains(lower) ||
          e.location.toLowerCase().contains(lower);
    }).toList();
  }

  // ─────────────────────────────────────────────
  // SharedPreferences – Volunteer Profile
  // ─────────────────────────────────────────────

  /// Save volunteer profile to local storage.
  Future<void> saveVolunteerProfile(Volunteer volunteer) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        AppConfig.keyVolunteerProfile, volunteer.toJsonString());
    await prefs.setBool(AppConfig.keyIsLoggedIn, true);
  }

  /// Load volunteer profile from local storage. Returns null if not found.
  Future<Volunteer?> loadVolunteerProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConfig.keyVolunteerProfile);
    if (jsonStr == null) return null;
    return Volunteer.fromJsonString(jsonStr);
  }

  /// Check whether a volunteer profile exists in local storage.
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConfig.keyIsLoggedIn) ?? false;
  }

  // ─────────────────────────────────────────────
  // SharedPreferences – Registered Events
  // ─────────────────────────────────────────────

  /// Save a list of registered event IDs to local storage.
  Future<void> saveRegisteredEvents(List<String> eventIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        AppConfig.keyRegisteredEvents, jsonEncode(eventIds));
  }

  /// Load registered event IDs from local storage.
  Future<List<String>> loadRegisteredEventIds() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(AppConfig.keyRegisteredEvents);
    if (jsonStr == null) return [];
    return List<String>.from(jsonDecode(jsonStr) as List);
  }

  /// Register a volunteer for an event. Persists the updated list.
  Future<List<String>> joinEvent(String eventId) async {
    final ids = await loadRegisteredEventIds();
    if (!ids.contains(eventId)) {
      ids.add(eventId);
      await saveRegisteredEvents(ids);
    }
    return ids;
  }

  /// Clear all local data (logout).
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
