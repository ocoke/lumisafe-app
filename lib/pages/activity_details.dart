import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lumisafe_app/models/activity_item.dart';

class ActivityDetailsPage extends StatefulWidget {
  const ActivityDetailsPage({super.key, required this.activity});

  final ActivityItem activity;

  @override
  State<ActivityDetailsPage> createState() => _ActivityDetailsPageState();
}

class _ActivityDetailsPageState extends State<ActivityDetailsPage> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final DateFormat _dateFormat = DateFormat.yMMMMEEEEd().add_jm();
  bool _isMarkingRead = false;
  bool _markedAsRead = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _markAsRead());
  }

  Future<void> _markAsRead() async {
    if (_markedAsRead || widget.activity.read) return;
    final user = _auth.currentUser;
    if (user == null) return;

    setState(() {
      _isMarkingRead = true;
    });

    try {
      await _db
          .collection('users')
          .doc(user.uid)
          .collection('activities')
          .doc(widget.activity.id)
          .update({'read': true});
      _markedAsRead = true;
    } catch (e) {
      debugPrint('Failed to mark activity as read: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isMarkingRead = false;
        });
      }
    }
  }

  void _closeWithResult() {
    Navigator.of(context).pop(widget.activity.read || _markedAsRead);
  }

  Future<bool> _handleWillPop() async {
    _closeWithResult();
    return false;
  }

  Color _priorityColor(int priority) {
    if (priority >= 3) {
      return Colors.red;
    }
    if (priority == 2) {
      return Colors.orange;
    }
    return Colors.grey;
  }

  String _priorityLabel(int priority) {
    switch (priority) {
      case 3:
        return 'High';
      case 2:
        return 'Medium';
      case 1:
        return 'Low';
      default:
        return 'None';
    }
  }

  String _formatType(String type) {
    if (type.isEmpty) return 'Notification';
    return type[0].toUpperCase() + type.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    final priorityColor = _priorityColor(activity.priority);
    final statusLabel =
        (activity.read || _markedAsRead) ? 'Read' : 'Unread';

    final details = <_DetailRow>[
      _DetailRow(
        icon: Icons.schedule_rounded,
        title: 'Received',
        value: _dateFormat.format(activity.timestamp.toLocal()),
      ),
      _DetailRow(
        icon: Icons.flag_outlined,
        title: 'Priority',
        value: _priorityLabel(activity.priority),
      ),
      _DetailRow(
        icon: Icons.notifications_outlined,
        title: 'Type',
        value: _formatType(activity.type),
      ),
      _DetailRow(
        icon: Icons.sell_outlined,
        title: 'Tagged device',
        value: activity.displayTag.isNotEmpty
            ? activity.displayTag
            : (activity.tagged.isNotEmpty ? activity.tagged : 'Not tagged'),
      ),
      if (activity.tagged.isNotEmpty)
        _DetailRow(
          icon: Icons.qr_code_2_outlined,
          title: 'Device ID',
          value: activity.tagged,
        ),
      _DetailRow(
        icon: Icons.mark_email_read_outlined,
        title: 'Status',
        value: statusLabel,
      ),
    ];

    return WillPopScope(
      onWillPop: _handleWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Activity Details'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _closeWithResult,
          ),
          bottom: _isMarkingRead
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(2),
                  child: LinearProgressIndicator(minHeight: 2),
                )
              : null,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                activity.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _DetailChip(
                    icon: Icons.flag_outlined,
                    label: _priorityLabel(activity.priority),
                    color: priorityColor,
                  ),
                  _DetailChip(
                    icon: Icons.notifications_outlined,
                    label: _formatType(activity.type),
                  ),
                  if (activity.displayTag.isNotEmpty)
                    _DetailChip(
                      icon: Icons.sell_outlined,
                      label: activity.displayTag,
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Message',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .outlineVariant
                        .withOpacity(0.5),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    activity.body.isNotEmpty
                        ? activity.body
                        : 'No additional information was included with this notification.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          height: 1.4,
                        ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Details',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceVariant
                      .withOpacity(0.45),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < details.length; i++) ...[
                      _DetailInfoRow(detail: details[i]),
                      if (i != details.length - 1)
                        Divider(
                          height: 24,
                          color: Theme.of(context)
                              .colorScheme
                              .outlineVariant
                              .withOpacity(0.4),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({
    required this.icon,
    required this.label,
    this.color,
  });

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color resolvedColor =
        color ?? Theme.of(context).colorScheme.primary;
    return Chip(
      avatar: Icon(
        icon,
        size: 16,
        color: resolvedColor,
      ),
      label: Text(label),
      backgroundColor: resolvedColor.withOpacity(0.12),
      side: BorderSide(color: resolvedColor.withOpacity(0.5)),
    );
  }
}

class _DetailRow {
  const _DetailRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({required this.detail});

  final _DetailRow detail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            detail.icon,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                detail.title,
                style: textTheme.bodySmall?.copyWith(
                  color: textTheme.bodySmall?.color?.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail.value,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
