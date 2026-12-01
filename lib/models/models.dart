import 'package:flutter/material.dart';

class PhotoBoothTemplate {
  final String id;
  final String name;
  final String category;
  final int photoCount;
  final Color frameColor;
  final Color accentColor;
  final String layout; // '2x2', 'strip4', 'polaroid'
  final bool isPopular;
  final bool isLiked;
  final String subtitle;

  const PhotoBoothTemplate({
    required this.id,
    required this.name,
    required this.category,
    this.photoCount = 4,
    required this.frameColor,
    required this.accentColor,
    this.layout = '2x2',
    this.isPopular = false,
    this.isLiked = false,
    required this.subtitle,
  });

  PhotoBoothTemplate copyWith({
    String? id,
    String? name,
    String? category,
    int? photoCount,
    Color? frameColor,
    Color? accentColor,
    String? layout,
    bool? isPopular,
    bool? isLiked,
    String? subtitle,
  }) {
    return PhotoBoothTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      photoCount: photoCount ?? this.photoCount,
      frameColor: frameColor ?? this.frameColor,
      accentColor: accentColor ?? this.accentColor,
      layout: layout ?? this.layout,
      isPopular: isPopular ?? this.isPopular,
      isLiked: isLiked ?? this.isLiked,
      subtitle: subtitle ?? this.subtitle,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'photoCount': photoCount,
    'frameColor': frameColor.toARGB32(),
    'accentColor': accentColor.toARGB32(),
    'layout': layout,
    'isPopular': isPopular,
    'isLiked': isLiked,
    'subtitle': subtitle,
  };

  factory PhotoBoothTemplate.fromJson(Map<String, dynamic> json) {
    return PhotoBoothTemplate(
      id: json['id'] as String? ?? 'tpl_default',
      name: json['name'] as String? ?? 'Classic',
      category: json['category'] as String? ?? 'Popular',
      photoCount: json['photoCount'] as int? ?? 4,
      frameColor: Color(json['frameColor'] as int? ?? 0xFFFFFFFF),
      accentColor: Color(json['accentColor'] as int? ?? 0xFFFF5D8F),
      layout: json['layout'] as String? ?? '2x2',
      isPopular: json['isPopular'] as bool? ?? false,
      isLiked: json['isLiked'] as bool? ?? false,
      subtitle: json['subtitle'] as String? ?? 'Memora Booth',
    );
  }
}

class PhotoBoothItem {
  final String id;
  final String title;
  final String date;
  final List<String> photoUrls;
  final PhotoBoothTemplate template;
  final bool isFavorite;
  final String category; // 'Photo Booth', 'Videos', 'Solo'
  final int likes;

  const PhotoBoothItem({
    required this.id,
    required this.title,
    required this.date,
    required this.photoUrls,
    required this.template,
    this.isFavorite = false,
    this.category = 'Photo Booth',
    this.likes = 12,
  });

  PhotoBoothItem copyWith({
    String? id,
    String? title,
    String? date,
    List<String>? photoUrls,
    PhotoBoothTemplate? template,
    bool? isFavorite,
    String? category,
    int? likes,
  }) {
    return PhotoBoothItem(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      photoUrls: photoUrls ?? this.photoUrls,
      template: template ?? this.template,
      isFavorite: isFavorite ?? this.isFavorite,
      category: category ?? this.category,
      likes: likes ?? this.likes,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date,
    'photoUrls': photoUrls,
    'template': template.toJson(),
    'isFavorite': isFavorite,
    'category': category,
    'likes': likes,
  };

  factory PhotoBoothItem.fromJson(Map<String, dynamic> json) {
    return PhotoBoothItem(
      id: json['id'] as String? ?? 'item_${DateTime.now().millisecondsSinceEpoch}',
      title: json['title'] as String? ?? 'Memora Session',
      date: json['date'] as String? ?? 'Today',
      photoUrls: (json['photoUrls'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      template: json['template'] != null
          ? PhotoBoothTemplate.fromJson(json['template'] as Map<String, dynamic>)
          : const PhotoBoothTemplate(
              id: 'tpl_default',
              name: 'Classic White',
              category: 'Popular',
              frameColor: Colors.white,
              accentColor: Color(0xFFFF5D8F),
              subtitle: 'Minimalist',
            ),
      isFavorite: json['isFavorite'] as bool? ?? false,
      category: json['category'] as String? ?? 'Photo Booth',
      likes: json['likes'] as int? ?? 0,
    );
  }
}

class StickerItem {
  final String id;
  final String symbol; // emoji or icon name
  final String label;

  const StickerItem({
    required this.id,
    required this.symbol,
    required this.label,
  });
}

class FilterPreset {
  final String id;
  final String name;
  final Color tintColor;
  final double blendOpacity;
  final bool isMonochrome;

  const FilterPreset({
    required this.id,
    required this.name,
    required this.tintColor,
    this.blendOpacity = 0.15,
    this.isMonochrome = false,
  });
}

class UserProfile {
  final String name;
  final String username;
  final String bio;
  final String avatarUrl;

  const UserProfile({
    required this.name,
    required this.username,
    required this.bio,
    required this.avatarUrl,
  });

  UserProfile copyWith({
    String? name,
    String? username,
    String? bio,
    String? avatarUrl,
  }) {
    return UserProfile(
      name: name ?? this.name,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'username': username,
    'bio': bio,
    'avatarUrl': avatarUrl,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String? ?? 'User',
      username: json['username'] as String? ?? '@user',
      bio: json['bio'] as String? ?? 'Capturing memories ✨',
      avatarUrl: json['avatarUrl'] as String? ?? '',
    );
  }
}

class UserAccount {
  final String username;
  final String phoneNumber;
  final String email;
  final String password;
  final String name;
  final String bio;
  final String avatarUrl;
  final String createdAt;

  const UserAccount({
    required this.username,
    required this.phoneNumber,
    required this.email,
    required this.password,
    required this.name,
    this.bio = 'Capturing little moments ✨ ♡',
    this.avatarUrl = 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500&auto=format&fit=crop&q=80',
    required this.createdAt,
  });

  UserAccount copyWith({
    String? username,
    String? phoneNumber,
    String? email,
    String? password,
    String? name,
    String? bio,
    String? avatarUrl,
    String? createdAt,
  }) {
    return UserAccount(
      username: username ?? this.username,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      password: password ?? this.password,
      name: name ?? this.name,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'username': username,
    'phoneNumber': phoneNumber,
    'email': email,
    'password': password,
    'name': name,
    'bio': bio,
    'avatarUrl': avatarUrl,
    'createdAt': createdAt,
  };

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      username: json['username'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      email: json['email'] as String? ?? '',
      password: json['password'] as String? ?? '',
      name: json['name'] as String? ?? (json['username'] as String? ?? 'User'),
      bio: json['bio'] as String? ?? 'Capturing little moments ✨ ♡',
      avatarUrl: json['avatarUrl'] as String? ??
          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500&auto=format&fit=crop&q=80',
      createdAt: json['createdAt'] as String? ?? DateTime.now().toIso8601String(),
    );
  }
}
