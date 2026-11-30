import 'package:flutter/material.dart';

import '../models/notification_record.dart';
import '../models/sensor_reading.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/navigation_helpers.dart';
import 'filter_history_screen.dart';
import 'sensor_detail_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppTheme.notificationsEnabled,
      builder: (context, enabled, _) => DetailScaffold(
        title: 'Notification',
        trailing: enabled
            ? TextButton(
                onPressed: NotificationCenter.instance.markAllRead,
                child: ValueListenableBuilder<List<NotificationRecord>>(
                  valueListenable: NotificationCenter.instance.records,
                  builder: (context, records, _) {
                    final unreadCount = records
                        .where(
                          (record) =>
                              record.folder == NotificationFolder.inbox &&
                              record.unread,
                        )
                        .length;
                    return Text(
                      unreadCount == 0 ? 'All Read' : 'Read All ($unreadCount)',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 12,
                      ),
                    );
                  },
                ),
              )
            : null,
        children: enabled
            ? [
                ValueListenableBuilder<List<NotificationRecord>>(
                  valueListenable: NotificationCenter.instance.records,
                  builder: (context, allRecords, _) {
                    final records = allRecords
                        .where(
                          (record) => record.folder == NotificationFolder.inbox,
                        )
                        .toList();
                    if (records.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 64),
                        child: Center(
                          child: Text(
                            'No notifications.',
                            style: TextStyle(color: AppColors.muted),
                          ),
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (
                          var index = 0;
                          index < records.length;
                          index++
                        ) ...[
                          if (index == 0 ||
                              records[index].today !=
                                  records[index - 1].today) ...[
                            if (index > 0) const SizedBox(height: 8),
                            Text(
                              records[index].today ? 'Today' : 'Earlier',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Dismissible(
                              key: ValueKey(records[index].id),
                              direction: DismissDirection.horizontal,
                              background: const _SwipeActionBackground(
                                icon: Icons.archive_outlined,
                                label: 'Archive',
                                alignment: Alignment.centerLeft,
                              ),
                              secondaryBackground: const _SwipeActionBackground(
                                icon: Icons.delete_outline_rounded,
                                label: 'Delete',
                                alignment: Alignment.centerRight,
                                destructive: true,
                              ),
                              onDismissed: (direction) {
                                final record = records[index];
                                final folder =
                                    direction == DismissDirection.startToEnd
                                    ? NotificationFolder.archived
                                    : NotificationFolder.deleted;
                                NotificationCenter.instance.move(
                                  record.id,
                                  folder,
                                );
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        folder == NotificationFolder.archived
                                            ? 'Notification archived.'
                                            : 'Notification moved to Recently Deleted.',
                                      ),
                                      action: SnackBarAction(
                                        label: 'Undo',
                                        onPressed: () =>
                                            NotificationCenter.instance.move(
                                              record.id,
                                              NotificationFolder.inbox,
                                            ),
                                      ),
                                    ),
                                  );
                              },
                              child: NotificationTile(
                                icon: records[index].icon,
                                title: records[index].title,
                                description: records[index].description,
                                date: records[index].date,
                                color: records[index].color,
                                unread: records[index].unread,
                                onTap: () {
                                  NotificationCenter.instance.markRead(
                                    records[index].id,
                                  );
                                  _openNotification(context, records[index]);
                                },
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ]
            : [
                surfaceCard(
                  child: Text(
                    'Notifications are turned off. You can turn them back on in Settings.',
                    style: TextStyle(color: AppColors.muted, height: 1.5),
                  ),
                ),
              ],
      ),
    );
  }
}

void _openNotification(BuildContext context, NotificationRecord record) {
  switch (record.destination) {
    case NotificationDestination.ph:
      pushPage(context, const PHAlertDetailsScreen());
    case NotificationDestination.turbidity:
      pushPage(context, SensorDetailScreen(sensor: sampleSensorReadings[2]));
    case NotificationDestination.flow:
      pushPage(context, SensorDetailScreen(sensor: sampleSensorReadings[4]));
    case NotificationDestination.maintenance:
      pushPage(context, const MaintenanceHistoryScreen());
  }
}

class _SwipeActionBackground extends StatelessWidget {
  const _SwipeActionBackground({
    required this.icon,
    required this.label,
    required this.alignment,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final Alignment alignment;
  final bool destructive;

  @override
  Widget build(BuildContext context) => Container(
    alignment: alignment,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    decoration: BoxDecoration(
      color: destructive ? AppColors.danger : AppColors.accent,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.header),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: AppColors.header,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class NotificationFolderScreen extends StatelessWidget {
  const NotificationFolderScreen({super.key, required this.folder});

  final NotificationFolder folder;

  @override
  Widget build(BuildContext context) {
    final title = folder == NotificationFolder.archived
        ? 'Archived Records'
        : 'Recently Deleted';
    return DetailScaffold(
      title: title,
      children: [
        ValueListenableBuilder<List<NotificationRecord>>(
          valueListenable: NotificationCenter.instance.records,
          builder: (context, _, _) {
            final records = NotificationCenter.instance.inFolder(folder);
            if (records.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 64),
                child: Center(
                  child: Text(
                    folder == NotificationFolder.archived
                        ? 'No archived records.'
                        : 'Recently deleted records will appear here.',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ),
              );
            }
            return Column(
              children: [
                for (final record in records)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: surfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  record.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Restore',
                                onPressed: () => NotificationCenter.instance
                                    .move(record.id, NotificationFolder.inbox),
                                icon: const Icon(Icons.restore_rounded),
                              ),
                              if (folder == NotificationFolder.archived)
                                IconButton(
                                  tooltip: 'Delete',
                                  onPressed: () =>
                                      NotificationCenter.instance.move(
                                        record.id,
                                        NotificationFolder.deleted,
                                      ),
                                  icon: const Icon(Icons.delete_outline),
                                )
                              else
                                IconButton(
                                  tooltip: 'Delete permanently',
                                  onPressed: () => NotificationCenter.instance
                                      .permanentlyDelete(record.id),
                                  icon: const Icon(
                                    Icons.delete_forever_outlined,
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            record.date,
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(record.description),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class PHAlertDetailsScreen extends StatelessWidget {
  const PHAlertDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'pH Alert Details',
      children: [
        surfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Pre-filtration',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  Text(
                    'Alert reading · not live',
                    style: TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '9.8',
                    style: TextStyle(fontSize: 48, fontWeight: FontWeight.w800),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 8, bottom: 9),
                    child: Text('pH', style: TextStyle(color: AppColors.muted)),
                  ),
                  Spacer(),
                  Text(
                    '1.3 above upper limit',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: AppColors.foreground, height: 1.4),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Reference range: 6.5 - 8.5',
                style: TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        const Padding(
          padding: EdgeInsets.fromLTRB(8, 8, 8, 4),
          child: Text(
            'pH Level Guide',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
          ),
        ),
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.danger, width: 2),
              ),
              child: const Center(
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.danger,
                ),
              ),
            ),
            const Text(
              '9.8',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Alkaline', style: TextStyle(fontSize: 14)),
                  Text(
                    'More alkaline than the commonly referenced drinking-water range.',
                    style: TextStyle(fontSize: 11, height: 1.3),
                  ),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down),
          ],
        ),
        const SizedBox(height: 15),
        const Text(
          'What to check?',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
        const SizedBox(height: 10),
        surfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Verify the measurement', style: TextStyle(fontSize: 13)),
              SizedBox(height: 4),
              Text(
                'Rinse the probe, check calibration and repeat the pre-filtration reading once it stabilizes.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              Divider(height: 24),
              Text('If it remains above range', style: TextStyle(fontSize: 13)),
              SizedBox(height: 4),
              Text(
                'Compare with pH history and have the source water and filtration setup reviewed.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        Text(
          'This alert concerns pre-filtration water. pH alone does not confirm drinking-water safety.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.45),
        ),
        const SizedBox(height: 28),
        const Text(
          'wag muna tong page na to!!!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 17),
        ),
      ],
    );
  }
}
