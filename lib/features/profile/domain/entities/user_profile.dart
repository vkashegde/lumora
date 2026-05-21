import 'package:equatable/equatable.dart';
import 'package:lumora/core/utils/map_utils.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    this.username,
    this.displayName,
    this.email,
    this.avatarUrl,
    this.bio,
    this.locale = 'en',
    this.themeMode = 'dark',
    this.preferences = const {},
    this.interests = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? username;
  final String? displayName;
  final String? email;
  final String? avatarUrl;
  final String? bio;
  final String locale;
  final String themeMode;
  final Map<String, dynamic> preferences;
  final List<ProfileInterest> interests;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get initials {
    final name = displayName ?? username ?? email ?? '?';
    if (name.isEmpty) return '?';
    return name[0].toUpperCase();
  }

  String get headline => displayName ?? username ?? email ?? 'User';

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final data = toStringKeyMap(json);
    return UserProfile(
      id: data['id'] as String,
      username: data['username'] as String?,
      displayName: data['display_name'] as String?,
      email: data['email'] as String?,
      avatarUrl: data['avatar_url'] as String?,
      bio: data['bio'] as String?,
      locale: data['locale'] as String? ?? 'en',
      themeMode: data['theme_mode'] as String? ?? 'dark',
      preferences: data['preferences'] is Map
          ? toStringKeyMap(data['preferences'])
          : {},
      interests: const [],
      createdAt: data['created_at'] != null
          ? DateTime.tryParse(data['created_at'] as String)
          : null,
      updatedAt: data['updated_at'] != null
          ? DateTime.tryParse(data['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        if (username != null) 'username': username,
        if (displayName != null) 'display_name': displayName,
        if (email != null) 'email': email,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
        if (bio != null) 'bio': bio,
        'locale': locale,
        'theme_mode': themeMode,
        'preferences': preferences,
      };

  UserProfile copyWith({
    String? username,
    String? displayName,
    String? email,
    String? avatarUrl,
    String? bio,
    String? locale,
    String? themeMode,
    Map<String, dynamic>? preferences,
    List<ProfileInterest>? interests,
  }) {
    return UserProfile(
      id: id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      preferences: preferences ?? this.preferences,
      interests: interests ?? this.interests,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, username, displayName, email, bio, themeMode, interests];
}

class ProfileInterest extends Equatable {
  const ProfileInterest({
    required this.id,
    required this.userId,
    required this.category,
    required this.label,
    this.referenceId,
    this.weight = 1,
    this.source = 'manual',
  });

  final String id;
  final String userId;
  final String category;
  final String label;
  final String? referenceId;
  final double weight;
  final String source;

  factory ProfileInterest.fromJson(Map<String, dynamic> json) {
    final data = toStringKeyMap(json);
    return ProfileInterest(
      id: data['id'] as String,
      userId: data['user_id'] as String,
      category: data['category'] as String,
      label: data['label'] as String,
      referenceId: data['reference_id'] as String?,
      weight: (data['weight'] as num?)?.toDouble() ?? 1,
      source: data['source'] as String? ?? 'manual',
    );
  }

  @override
  List<Object?> get props => [id, category, label, referenceId];
}
