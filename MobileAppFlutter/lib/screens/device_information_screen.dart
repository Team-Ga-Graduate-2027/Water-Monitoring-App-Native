import 'package:flutter/material.dart';

import '../models/device_connection.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class DeviceInformationScreen extends StatelessWidget {
  const DeviceInformationScreen({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: DeviceConnection.connected,
    builder: (context, connected, _) => DetailScaffold(
      title: 'Information & Connection',
      children: [
        const SectionTitle('Device Information'),
        const SizedBox(height: 16),
        const Text(
          'Salin-Suri Mobile App',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        Text(
          'Water Quality Monitoring System',
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        const Text(
          'Sensors Used',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        for (final sensor in const [
          'DFRobot Gravity Analog pH Sensor V2',
          'DFRobot Analog TDS Sensor',
          'DFRobot Analog Turbidity Sensor',
          'DS18B20 Waterproof Temperature Sensor',
          'YF-S201 Water Flow Sensor',
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Text(sensor, style: TextStyle(color: AppColors.muted)),
          ),
        const Divider(height: 32),
        const SectionTitle('Device Connection'),
        const SizedBox(height: 18),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Connection Status',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              connected ? 'Connected' : 'Disconnected',
              style: TextStyle(
                color: connected ? AppColors.accent : AppColors.danger,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.wifi_rounded,
              size: 52,
              color: connected ? AppColors.accent : AppColors.muted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Salin-Suri Device',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'ESP-32 Monitoring Device',
                    style: TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 64, top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Device ID: ${DeviceConnection.deviceId}',
                style: TextStyle(color: AppColors.muted, fontSize: 11),
              ),
              const SizedBox(height: 4),
              Text(
                'Last Updated: ${DeviceConnection.lastUpdated}',
                style: TextStyle(color: AppColors.muted, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            const Expanded(child: Text('Connection Type')),
            Text('Wi-Fi', style: TextStyle(color: AppColors.muted)),
          ],
        ),
        const Divider(height: 32),
        PrimaryButton(
          label: connected ? 'Disconnect Device' : 'Connect Device',
          onPressed: () => connected
              ? _confirmDisconnect(context)
              : DeviceConnection.connected.value = true,
        ),
      ],
    ),
  );

  Future<void> _confirmDisconnect(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disconnect device?'),
        content: const Text(
          'Live readings will stop until the device is connected again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );
    if (confirmed == true) DeviceConnection.connected.value = false;
  }
}
