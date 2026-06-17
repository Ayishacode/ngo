// volunteer.dart
// Data model representing a Volunteer and an Event

import 'dart:convert';

/// Represents a volunteer user profile.
class Volunteer {
  final String id;
  final String fullName;
  final String email;
  final String mobileNumber;
  final String city;
  final String interests;
  final List<String> registeredEventIds;

  Volunteer({
    required this.id,
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    required this.city,
    required this.interests,
    this.registeredEventIds = const [],
  });

  /// Creates a copy with optional field overrides.
  Volunteer copyWith({
    String? id,
    String? fullName,
    String? email,
    String? mobileNumber,
    String? city,
    String? interests,
    List<String>? registeredEventIds,
  }) {
    return Volunteer(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      city: city ?? this.city,
      interests: interests ?? this.interests,
      registeredEventIds: registeredEventIds ?? this.registeredEventIds,
    );
  }

  /// Serialize to JSON map.
  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'mobileNumber': mobileNumber,
        'city': city,
        'interests': interests,
        'registeredEventIds': registeredEventIds,
      };

  /// Deserialize from JSON map.
  factory Volunteer.fromJson(Map<String, dynamic> json) => Volunteer(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        mobileNumber: json['mobileNumber'] as String,
        city: json['city'] as String,
        interests: json['interests'] as String,
        registeredEventIds: List<String>.from(json['registeredEventIds'] ?? []),
      );

  /// Encode to JSON string (for SharedPreferences).
  String toJsonString() => jsonEncode(toJson());

  /// Decode from JSON string (from SharedPreferences).
  factory Volunteer.fromJsonString(String source) =>
      Volunteer.fromJson(jsonDecode(source) as Map<String, dynamic>);
}

/// Represents a community service event posted by an NGO.
class Event {
  final String id;
  final String name;
  final String description;
  final String ngoName;
  final String location;
  final DateTime dateTime;
  final int availableSlots;
  final String volunteerRequirements;
  final String imageUrl;

  Event({
    required this.id,
    required this.name,
    required this.description,
    required this.ngoName,
    required this.location,
    required this.dateTime,
    required this.availableSlots,
    required this.volunteerRequirements,
    this.imageUrl = '',
  });

  /// Serialize to JSON map.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'ngoName': ngoName,
        'location': location,
        'dateTime': dateTime.toIso8601String(),
        'availableSlots': availableSlots,
        'volunteerRequirements': volunteerRequirements,
        'imageUrl': imageUrl,
      };

  /// Deserialize from JSON map.
  factory Event.fromJson(Map<String, dynamic> json) => Event(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        ngoName: json['ngoName'] as String,
        location: json['location'] as String,
        dateTime: DateTime.parse(json['dateTime'] as String),
        availableSlots: json['availableSlots'] as int,
        volunteerRequirements: json['volunteerRequirements'] as String,
        imageUrl: json['imageUrl'] as String? ?? '',
      );
}
