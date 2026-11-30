import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => DetailScaffold(
    title: 'About Salin-Suri',
    children: [
      const _AboutHeading('About the Application'),
      Text(
        'Salin-Suri is a mobile application designed to monitor and assess water-quality parameters through a multi-sensor embedded monitoring system.',
        style: TextStyle(color: AppColors.muted, height: 1.3),
      ),
      const SizedBox(height: 6),
      Text(
        'It provides real-time sensor readings, historical data, and pre-filtration and post-filtration comparisons to help users observe changes in water quality throughout the filtration process.',
        style: TextStyle(color: AppColors.muted, height: 1.3),
      ),
      const SizedBox(height: 12),
      const _AboutHeading('Our Purpose'),
      Text(
        'To provide accessible and understandable water-quality monitoring information through sensor-based measurements and data visualization.',
        style: TextStyle(color: AppColors.muted, height: 1.3),
      ),
      const SizedBox(height: 12),
      const _AboutHeading('Key Features'),
      const _AboutBullet('Real-time water-quality monitoring'),
      const _AboutBullet('Pre-filtration and post-filtration comparison'),
      const _AboutBullet('Historical sensor readings and trend analysis'),
      const _AboutBullet('Filtration system information'),
      const _AboutBullet('Filter maintenance tracking'),
      const _AboutBullet('Device connection and monitoring status'),
      const SizedBox(height: 12),
      const _AboutHeading('Monitored Parameters'),
      const _AboutBullet('pH Level'),
      const _AboutBullet('Temperature'),
      const _AboutBullet('Turbidity'),
      const _AboutBullet('Total Dissolved Solids (TDS)'),
      const SizedBox(height: 12),
      const _AboutHeading('Important Notice'),
      Text(
        'Salin-Suri is intended for monitoring water-quality parameters for household washing and cleaning applications. Its measurements and reference comparisons do not establish that water is safe for drinking or human consumption.',
        style: TextStyle(color: AppColors.muted, height: 1.3),
      ),
      const SizedBox(height: 28),
      Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Salin-Suri',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              'Water Quality Monitoring System',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 4),
            Text(
              'Version 1.0.0',
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
            const SizedBox(height: 2),
            Text(
              '© 2026 Salin-Suri. All rights reserved.',
              style: TextStyle(color: AppColors.muted, fontSize: 9),
            ),
          ],
        ),
      ),
    ],
  );
}

class _AboutHeading extends StatelessWidget {
  const _AboutHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      text,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
    ),
  );
}

class _AboutBullet extends StatelessWidget {
  const _AboutBullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 8, bottom: 1),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('•  ', style: TextStyle(color: AppColors.muted)),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: AppColors.muted, height: 1.2),
          ),
        ),
      ],
    ),
  );
}
