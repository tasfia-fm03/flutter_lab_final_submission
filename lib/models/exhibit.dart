import 'package:flutter/foundation.dart';

@immutable
class Exhibit {
  final String id;
  final String userId;
  final String title;
  final String whatHappened;
  final String whatChanged;
  final String lesson;
  final String tag; // e.g., resilience, patience
  final DateTime createdAt;
  final DateTime updatedAt;

  const Exhibit({
    required this.id,
    required this.userId,
    required this.title,
    required this.whatHappened,
    required this.whatChanged,
    required this.lesson,
    required this.tag,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Exhibit.fromMap(Map<String, dynamic> map) {
    DateTime parseDt(dynamic v) {
      if (v is DateTime) return v;
      if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
      return DateTime.now();
    }

    return Exhibit(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: (map['title'] as String?) ?? '',
      whatHappened: (map['what_happened'] as String?) ?? '',
      whatChanged: (map['what_changed'] as String?) ?? '',
      lesson: (map['lesson'] as String?) ?? '',
      tag: (map['tag'] as String?) ?? 'growth',
      createdAt: parseDt(map['created_at']),
      updatedAt: parseDt(map['updated_at']),
    );
  }

  Map<String, dynamic> toInsertMap() => {
        'title': title,
        'what_happened': whatHappened,
        'what_changed': whatChanged,
        'lesson': lesson,
        'tag': tag,
      };

  Map<String, dynamic> toUpdateMap() => {
        ...toInsertMap(),
        'updated_at': DateTime.now().toIso8601String(),
      };
}
