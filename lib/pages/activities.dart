import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lumisafe_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:lumisafe_app/models/activity_item.dart';
import 'package:lumisafe_app/pages/activity_details.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ScrollController _scrollController = ScrollController();

  static const int _pageSize = 10;

  List<ActivityItem> _activities = [];
  DocumentSnapshot<Map<String, dynamic>>? _lastDocument;
  bool _initialLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  bool _isRefreshing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchActivities(reset: true);
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchActivities({bool reset = false}) async {
    final user = _auth.currentUser;

    if (user == null) {
      if (!mounted) return;
      setState(() {
        _activities = [];
        _initialLoading = false;
        _hasMore = false;
        _errorMessage = null;
      });
      return;
    }

    if (!reset && (!_hasMore || _isLoadingMore)) {
      return;
    }

    if (reset) {
      if (!mounted) return;
      setState(() {
        if (!_isRefreshing) {
          _initialLoading = true;
          _activities = [];
        }
        _hasMore = true;
        _lastDocument = null;
        _errorMessage = null;
      });
    } else {
      if (!mounted) return;
      setState(() {
        _isLoadingMore = true;
        _errorMessage = null;
      });
    }

    try {
      Query<Map<String, dynamic>> query = _db
          .collection('users')
          .doc(user.uid)
          .collection('activities')
          .orderBy('timestamp', descending: true)
          .limit(_pageSize);

      if (!reset && _lastDocument != null) {
        query = query.startAfterDocument(_lastDocument!);
      }

      final snapshot = await query.get();
      final newItems = snapshot.docs.map(ActivityItem.fromDocument).toList();

      // for each newItem, fetch the tagged field and add a new field for displayTag
      // add a place to cache displayTag name (if match)
      final Map<String, String> _displayTagCache = {};
      for (var item in newItems) {
        if (item.tagged.isNotEmpty &&
            !_displayTagCache.containsKey(item.tagged)) {
          final taggedDoc =
              await _db.collection('devices').doc(item.tagged).get();
          if (taggedDoc.exists) {
            final data = taggedDoc.data();
            if (data != null && data.containsKey('name')) {
              item.displayTag = data['name'] as String;
              _displayTagCache[item.tagged] = item.displayTag;
            } else {
              item.displayTag = 'Unknown Device';
            }
          } else {
            item.displayTag = 'Unknown Device';
          }
        } else if (_displayTagCache.containsKey(item.tagged)) {
          item.displayTag = _displayTagCache[item.tagged]!;
        } else {
          item.displayTag = 'Unknown Device';
        }
      }

      if (!mounted) return;
      setState(() {
        if (reset) {
          _activities = newItems;
        } else {
          _activities.addAll(newItems);
        }
        if (snapshot.docs.isNotEmpty) {
          _lastDocument = snapshot.docs.last;
        }
        _hasMore = newItems.length == _pageSize;
      });
    } catch (e) {
      debugPrint('Failed to load activities: $e');
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Unable to load activities right now. Pull down to try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          if (reset) {
            _initialLoading = false;
          }
          _isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;
    if (mounted) {
      setState(() {
        _isRefreshing = true;
      });
    }
    await _fetchActivities(reset: true);
    if (mounted) {
      setState(() {
        _isRefreshing = false;
      });
    }
  }

  Future<void> _handleActivityTap(ActivityItem activity) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ActivityDetailsPage(activity: activity),
      ),
    );
    if (!mounted) return;
    _markActivityAsReadLocally(activity.id);
  }

  void _markActivityAsReadLocally(String activityId) {
    final index = _activities.indexWhere((element) => element.id == activityId);
    if (index == -1) {
      return;
    }
    final existing = _activities[index];
    if (existing.read) {
      return;
    }
    setState(() {
      _activities[index] = existing.copyWith(read: true);
    });
  }

  void _handleScroll() {
    if (!_scrollController.hasClients ||
        _initialLoading ||
        _isLoadingMore ||
        !_hasMore) {
      return;
    }

    if (_scrollController.position.extentAfter < 200) {
      _fetchActivities();
    }
  }

  Color _priorityColor(int priority, ColorScheme scheme) {
    if (priority >= 3) {
      return Colors.red;
    }
    if (priority == 2) {
      return Colors.orange;
    }
    return Colors.grey;
  }

  String _priorityMsg(int priority) {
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

  IconData _iconForType(String type) {
    switch (type.toLowerCase()) {
      case 'alert':
        return Icons.warning_amber_rounded;
      case 'info':
        return Icons.info_outline;
      case 'system':
        return Icons.settings_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  String _formatType(String rawType) {
    if (rawType.isEmpty) return 'Notification';
    return rawType[0].toUpperCase() + rawType.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Title(
                color: Colors.black,
                child: Padding(
                  padding: const EdgeInsets.only(top: 32, bottom: 12),
                  child: Transform(
                    transform: Matrix4.identity()..scale(1.0, 0.94),
                    alignment: Alignment.center,
                    child: Text(
                      l10n.activities,
                      style: const TextStyle(
                        fontSize: 45,
                        letterSpacing: -3,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              // Text(
              //   l10n.recentActivities,
              //   style: Theme.of(context).textTheme.titleMedium?.copyWith(
              //         fontWeight: FontWeight.w600,
              //         letterSpacing: -0.3,
              //       ),
              // ),
              // const SizedBox(height: 12),
              const SizedBox(height: 8),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _buildStatusWidget(colorScheme),
              ),
              const SizedBox(height: 8),
              Expanded(child: _buildActivityList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusWidget(ColorScheme colorScheme) {
    final bool showLoader = _initialLoading && !_isRefreshing;
    if (showLoader) {
      return const _InlineLoader(key: ValueKey('activities_loader'));
    }
    if (_errorMessage != null) {
      return _ErrorBanner(
        key: const ValueKey('error_banner'),
        message: _errorMessage!,
        colorScheme: colorScheme,
      );
    }
    return const SizedBox(key: ValueKey('status_spacer'));
  }

  Widget _buildActivityList() {
    if (_initialLoading && _activities.isEmpty) {
      return RefreshIndicator(
        onRefresh: _handleRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 200),
          ],
        ),
      );
    }

    if (_activities.isEmpty) {
      return RefreshIndicator(
        onRefresh: _handleRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            _EmptyState(),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        itemCount: _activities.length + (_isLoadingMore ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index >= _activities.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          }

          final activity = _activities[index];
          return _ActivityCard(
            activity: activity,
            priorityColor: _priorityColor(
                activity.priority, Theme.of(context).colorScheme),
            priorityLabel: _priorityMsg(activity.priority),
            icon: _iconForType(activity.type),
            formattedTime: DateFormat.yMMMd()
                .add_jm()
                .format(activity.timestamp.toLocal()),
            typeLabel: _formatType(activity.type),
            onTap: () => _handleActivityTap(activity),
          );
        },
      ),
    );
  }
}

class _InlineLoader extends StatelessWidget {
  const _InlineLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return const LinearProgressIndicator(minHeight: 4);
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    required this.message,
    required this.colorScheme,
    super.key,
  });

  final String message;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: colorScheme.onErrorContainer,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.activity,
    required this.priorityColor,
    required this.icon,
    required this.formattedTime,
    required this.typeLabel,
    required this.priorityLabel,
    required this.onTap,
  });

  final ActivityItem activity;
  final Color priorityColor;
  final IconData icon;
  final String formattedTime;
  final String typeLabel;
  final String priorityLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool isUnread = !activity.read;

    return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isUnread
                ? colorScheme.primary.withOpacity(0.3)
                : colorScheme.outlineVariant.withOpacity(0.4),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: priorityColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        color: priorityColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activity.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formattedTime,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.color
                                          ?.withOpacity(0.7),
                                    ),
                          ),
                        ],
                      ),
                    ),
                    if (isUnread)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 8),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'NEW',
                          style: TextStyle(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  activity.body,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.35,
                        letterSpacing: -0.1,
                      ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (activity.displayTag.isNotEmpty)
                      Chip(
                        avatar: const Icon(
                          Icons.tag,
                          size: 16,
                        ),
                        label: Text(_shortTag(activity.displayTag)),
                      ),
                    Chip(
                      avatar: Icon(
                        icon,
                        size: 16,
                        color: priorityColor,
                      ),
                      label: Text(typeLabel),
                      side: BorderSide(color: priorityColor.withOpacity(0.4)),
                      backgroundColor: priorityColor.withOpacity(0.08),
                    ),
                    Chip(
                      label: Text(priorityLabel),
                      side: BorderSide(color: priorityColor.withOpacity(0.4)),
                      backgroundColor: priorityColor.withOpacity(0.15),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ));
  }

  static String _shortTag(String tag) {
    if (tag.length <= 10) return tag;
    return '${tag.substring(0, 6)}…${tag.substring(tag.length - 4)}';
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.notifications_outlined,
          size: 64,
          color: Theme.of(context).colorScheme.outline,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.recentActivities,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'There is no notifications yet.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
