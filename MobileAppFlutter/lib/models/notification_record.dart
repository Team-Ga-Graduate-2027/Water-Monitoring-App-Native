import 'package:flutter/material.dart';

enum NotificationFolder { inbox, archived, deleted }

enum NotificationDestination { ph, turbidity, flow, maintenance }

class NotificationRecord {
  const NotificationRecord({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.icon,
    required this.color,
    required this.destination,
    this.unread = false,
    this.today = false,
    this.folder = NotificationFolder.inbox,
  });

  factory NotificationRecord.sensorAlert({
    required String id,
    required String stage,
    required String parameter,
    required String reading,
    required String condition,
    required String reference,
    required String date,
    required IconData icon,
    required NotificationDestination destination,
    bool unread = false,
    bool today = false,
  }) => NotificationRecord(
    id: id,
    title: '$stage $parameter Alert',
    description:
        '$stage $parameter measured $reading, $condition the reference $reference.',
    date: date,
    icon: icon,
    color: const Color(0xFFFF4545),
    destination: destination,
    unread: unread,
    today: today,
  );

  final String id;
  final String title;
  final String description;
  final String date;
  final IconData icon;
  final Color color;
  final NotificationDestination destination;
  final bool unread;
  final bool today;
  final NotificationFolder folder;

  NotificationRecord copyWith({
    String? description,
    bool? unread,
    NotificationFolder? folder,
  }) => NotificationRecord(
    id: id,
    title: title,
    description: description ?? this.description,
    date: date,
    icon: icon,
    color: color,
    destination: destination,
    unread: unread ?? this.unread,
    today: today,
    folder: folder ?? this.folder,
  );
}

class NotificationCenter {
  NotificationCenter._();

  static final NotificationCenter instance = NotificationCenter._();

  final ValueNotifier<List<NotificationRecord>> records = ValueNotifier([
    NotificationRecord.sensorAlert(
      id: 'ph-alert',
      stage: 'Pre-filtration',
      parameter: 'pH',
      reading: '9.8',
      condition: 'above',
      reference: 'range of 6.5-8.5',
      date: '27/10/26, 9:10 am',
      icon: Icons.error_outline_rounded,
      destination: NotificationDestination.ph,
      unread: true,
      today: true,
    ),
    NotificationRecord.sensorAlert(
      id: 'turbidity-alert',
      stage: 'Post-filtration',
      parameter: 'turbidity',
      reading: '4.2 NTU',
      condition: 'above',
      reference: '1.0 NTU target',
      date: '26/10/26, 3:45 pm',
      icon: Icons.error_outline_rounded,
      destination: NotificationDestination.turbidity,
    ),
    NotificationRecord.sensorAlert(
      id: 'flow-notice',
      stage: 'Intake',
      parameter: 'flow rate',
      reading: '12 L/min',
      condition: 'below',
      reference: '20 L/min minimum',
      date: '24/10/26, 8:05 am',
      icon: Icons.error_outline_rounded,
      destination: NotificationDestination.flow,
    ),
    const NotificationRecord(
      id: 'maintenance-alert',
      title: 'Maintenance Alert',
      description: 'Routine maintenance is due. Check and clean the filters to maintain system performance.',
      date: '24/10/26, 8:05 am',
      icon: Icons.build_outlined,
      color: Color(0xFF72CE99),
      destination: NotificationDestination.maintenance,
    ),
  ]);

  List<NotificationRecord> inFolder(NotificationFolder folder) =>
      records.value.where((record) => record.folder == folder).toList();

  void markRead(String id) =>
      _update(id, (record) => record.copyWith(unread: false));

  void markAllRead() {
    records.value = [
      for (final record in records.value) record.copyWith(unread: false),
    ];
  }

  void move(String id, NotificationFolder folder) =>
      _update(id, (record) => record.copyWith(folder: folder));

  void permanentlyDelete(String id) {
    records.value = records.value.where((record) => record.id != id).toList();
  }

  void _update(
    String id,
    NotificationRecord Function(NotificationRecord) update,
  ) {
    records.value = [
      for (final record in records.value)
        if (record.id == id) update(record) else record,
    ];
  }
}
