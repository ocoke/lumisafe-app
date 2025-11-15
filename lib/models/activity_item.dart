import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityItem {
  ActivityItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.priority,
    required this.read,
    required this.tagged,
    required this.type,
    this.displayTag = '',
  });

  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final int priority;
  final bool read;
  final String tagged;
  final String type;
  String displayTag;

  factory ActivityItem.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final dynamic rawTimestamp = data['timestamp'];

    DateTime timestamp = DateTime.now();
    if (rawTimestamp is Timestamp) {
      timestamp = rawTimestamp.toDate();
    } else if (rawTimestamp is DateTime) {
      timestamp = rawTimestamp;
    } else if (rawTimestamp is String) {
      timestamp = DateTime.tryParse(rawTimestamp) ?? DateTime.now();
    }

    return ActivityItem(
      id: doc.id,
      title: (data['title'] as String?)?.trim().isNotEmpty == true
          ? data['title']
          : 'Notification',
      body: (data['body'] as String?)?.trim().isNotEmpty == true
          ? data['body']
          : '',
      timestamp: timestamp,
      priority: (data['priority'] is int)
          ? data['priority'] as int
          : int.tryParse('${data['priority'] ?? 0}') ?? 0,
      read: data['read'] == true,
      tagged: (data['tagged'] as String?) ?? '',
      displayTag: (data['displayTag'] as String?) ?? '',
      type: (data['type'] as String?) ?? 'notification',
    );
  }

  ActivityItem copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? timestamp,
    int? priority,
    bool? read,
    String? tagged,
    String? type,
    String? displayTag,
  }) {
    return ActivityItem(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      timestamp: timestamp ?? this.timestamp,
      priority: priority ?? this.priority,
      read: read ?? this.read,
      tagged: tagged ?? this.tagged,
      type: type ?? this.type,
      displayTag: displayTag ?? this.displayTag,
    );
  }
}
