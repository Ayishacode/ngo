// app_config.dart
// Central configuration for the NGO Volunteer Connect app

class AppConfig {
  // App information
  static const String appName = 'NGO Volunteer Connect';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Connecting Volunteers with Communities';

  // API base URL (mock / replace with real endpoint)
  static const String baseUrl = 'https://api.ngovolunteer.example.com';

  // SharedPreferences keys
  static const String keyVolunteerProfile = 'volunteer_profile';
  static const String keyRegisteredEvents = 'registered_events';
  static const String keyIsLoggedIn = 'is_logged_in';

  // Splash screen duration (seconds)
  static const int splashDuration = 3;

  // UI constants
  static const double defaultPadding = 16.0;
  static const double cardBorderRadius = 12.0;
}
