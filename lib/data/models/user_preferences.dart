import 'package:flutter/material.dart';

enum NoteViewMode { grid, list }

enum NoteSortBy { updated, created }

class UserPreferences {
  const UserPreferences({
    this.themeMode = ThemeMode.system,
    this.noteFontSize = 16,
    this.viewMode = NoteViewMode.grid,
    this.sortBy = NoteSortBy.updated,
    this.defaultColor,
    this.updatedAt,
  });

  final ThemeMode themeMode;
  final double noteFontSize;
  final NoteViewMode viewMode;
  final NoteSortBy sortBy;
  final int? defaultColor;
  final DateTime? updatedAt;

  UserPreferences copyWith({
    ThemeMode? themeMode,
    double? noteFontSize,
    NoteViewMode? viewMode,
    NoteSortBy? sortBy,
    int? defaultColor,
    bool clearDefaultColor = false,
    DateTime? updatedAt,
  }) =>
      UserPreferences(
        themeMode: themeMode ?? this.themeMode,
        noteFontSize: noteFontSize ?? this.noteFontSize,
        viewMode: viewMode ?? this.viewMode,
        sortBy: sortBy ?? this.sortBy,
        defaultColor: clearDefaultColor ? null : (defaultColor ?? this.defaultColor),
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'theme_mode': themeMode.name,
        'note_font_size': noteFontSize,
        'view_mode': viewMode.name,
        'sort_by': sortBy.name,
        'default_color': defaultColor,
        'updated_at': updatedAt?.toUtc().toIso8601String(),
      };

  factory UserPreferences.fromJson(Map<String, dynamic> j) {
    T pick<T extends Enum>(List<T> values, dynamic name, T fallback) {
      for (final v in values) {
        if (v.name == name) return v;
      }
      return fallback;
    }

    return UserPreferences(
      themeMode: pick(ThemeMode.values, j['theme_mode'], ThemeMode.system),
      noteFontSize: ((j['note_font_size'] as num?) ?? 16).toDouble().clamp(12, 28).toDouble(),
      viewMode: pick(NoteViewMode.values, j['view_mode'], NoteViewMode.grid),
      sortBy: pick(NoteSortBy.values, j['sort_by'], NoteSortBy.updated),
      defaultColor: (j['default_color'] as num?)?.toInt(),
      updatedAt: j['updated_at'] is String
          ? DateTime.tryParse(j['updated_at'] as String)
          : null,
    );
  }
}
