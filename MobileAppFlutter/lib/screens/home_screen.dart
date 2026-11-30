import 'package:flutter/material.dart';

import '../models/device_connection.dart';
import '../models/sensor_reading.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/navigation_helpers.dart';
import 'history_screen.dart';
import 'sensor_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onSeeSensors});

  final VoidCallback onSeeSensors;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _postFiltration = false;

  @override
  Widget build(BuildContext context) {
    final sensors = [
      sampleSensorReadings[4],
      sampleSensorReadings[0],
      sampleSensorReadings[1],
      sampleSensorReadings[2],
      sampleSensorReadings[3],
    ];
    final readings = _postFiltration
        ? sampleSensorReadings
              .map((sensor) => sensor.copyWith(value: sensor.postValue))
              .toList()
        : sampleSensorReadings;
    return Column(
      children: [
        const AppHeader(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(child: SectionTitle('Sensors')),
                    TextButton(
                      onPressed: widget.onSeeSensors,
                      child: const Text(
                        'See All →',
                        style: TextStyle(color: AppColors.accent),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 136,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: sensors.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final sensor = sensors[index];
                      return SizedBox(
                        width: 143,
                        child: SensorCard(
                          sensor: sensor,
                          compact: true,
                          onTap: () => pushPage(
                            context,
                            SensorDetailScreen(sensor: sensor),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 23,
                      height: 23,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.sensors_rounded,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionTitle('Live Dashboard'),
                          const SizedBox(height: 2),
                          Text(
                            'Last Updated: September 24 • 10:37 am',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                StageSwitch(
                  postFiltration: _postFiltration,
                  onChanged: (value) => setState(() => _postFiltration = value),
                ),
                const SizedBox(height: 4),
                surfaceCard(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                  child: Row(
                    children: [
                      for (var index = 0; index < 4; index++) ...[
                        if (index > 0)
                          const SizedBox(
                            height: 42,
                            child: VerticalDivider(
                              width: 1,
                              color: Color(0xFF596060),
                            ),
                          ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                _homeMetricName(readings[index].name),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                readings[index].value,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _StatusCard(
                        title: 'Within Range',
                        subtitle: 'Water Quality Range',
                      ),
                    ),
                    const SizedBox(width: 8),
                    ValueListenableBuilder<bool>(
                      valueListenable: DeviceConnection.connected,
                      builder: (context, connected, _) => Expanded(
                        child: _StatusCard(
                          title: connected ? 'Connected' : 'Disconnected',
                          subtitle: 'Device Status',
                          statusColor: connected
                              ? AppColors.accent
                              : AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const SectionTitle('Monitoring Insights'),
                const SizedBox(height: 4),
                _InsightTile(
                  title: 'pH Level Monitoring',
                  subtitle: 'View detailed pH Level changes',
                  onOpen: () => pushPage(
                    context,
                    SensorDetailScreen(sensor: sampleSensorReadings[1]),
                  ),
                ),
                _InsightTile(
                  title: 'Water Temperature Monitoring',
                  subtitle: 'View detailed temperature changes',
                  onOpen: () => pushPage(
                    context,
                    SensorDetailScreen(sensor: sampleSensorReadings[0]),
                  ),
                ),
                _InsightTile(
                  title: 'Turbidity Monitoring',
                  subtitle: 'View detailed turbidity changes',
                  onOpen: () => pushPage(
                    context,
                    SensorDetailScreen(sensor: sampleSensorReadings[2]),
                  ),
                ),
                _InsightTile(
                  title: 'TDS Monitoring',
                  subtitle: 'View detailed TDS changes',
                  onOpen: () => pushPage(
                    context,
                    SensorDetailScreen(sensor: sampleSensorReadings[3]),
                  ),
                ),
                _InsightTile(
                  title: 'Water Flow Monitoring',
                  subtitle: 'View detailed water flow changes',
                  onOpen: () => pushPage(
                    context,
                    SensorDetailScreen(sensor: sampleSensorReadings[4]),
                  ),
                ),
                _InsightTile(
                  title: 'Water quality history',
                  subtitle: 'Review historical readings and trends',
                  onOpen: () => pushPage(context, const HistoryScreen()),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _homeMetricName(String name) => name == 'pH level' ? 'pH level' : name;
}

class _InsightTile extends StatelessWidget {
  const _InsightTile({
    required this.title,
    required this.subtitle,
    required this.onOpen,
  });

  final String title;
  final String subtitle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 15)),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(color: AppColors.muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios_rounded, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.title,
    required this.subtitle,
    this.statusColor = AppColors.accent,
  });

  final String title;
  final String subtitle;
  final Color statusColor;

  @override
  Widget build(BuildContext context) => Container(
    height: 78,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.circle, color: statusColor, size: 7),
            const SizedBox(width: 5),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(subtitle, style: const TextStyle(fontSize: 11)),
      ],
    ),
  );
}
