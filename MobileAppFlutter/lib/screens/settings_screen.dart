import 'package:flutter/material.dart';

import '../models/notification_record.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/navigation_helpers.dart';
import 'about_screen.dart';
import 'device_information_screen.dart';
import 'notifications_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AppHeader(
        onNotifications: () => pushPage(context, const NotificationsScreen()),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
          children: [
            _SettingsGroup(
              title: 'Device',
              description:
                  'Manage your device connection and hardware details.',
              items: [
                _SettingsOption(
                  title: 'Information & Connection',
                  onTap: () =>
                      pushPage(context, const DeviceInformationScreen()),
                ),
                _SettingsOption(
                  title: 'About Salin-Suri',
                  onTap: () => pushPage(context, const AboutScreen()),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _SettingsGroup(
              title: 'App',
              description: 'Customize your app experience and preferences.',
              items: [
                _SettingsOption(
                  title: 'Dark Mode',
                  trailing: ValueListenableBuilder<ThemeMode>(
                    valueListenable: AppTheme.themeMode,
                    builder: (context, themeMode, _) => Switch.adaptive(
                      value: themeMode == ThemeMode.dark,
                      activeThumbColor: AppColors.accent,
                      activeTrackColor: AppColors.accent.withValues(alpha: .3),
                      onChanged: (value) {
                        AppTheme.themeMode.value = value
                            ? ThemeMode.dark
                            : ThemeMode.light;
                      },
                    ),
                  ),
                ),
                _SettingsOption(
                  title: 'Notifications',
                  trailing: ValueListenableBuilder<bool>(
                    valueListenable: AppTheme.notificationsEnabled,
                    builder: (context, enabled, _) => Switch.adaptive(
                      value: enabled,
                      activeThumbColor: AppColors.accent,
                      onChanged: (value) =>
                          AppTheme.notificationsEnabled.value = value,
                    ),
                  ),
                ),
                _SettingsOption(
                  title: 'Archived Records',
                  onTap: () => pushPage(
                    context,
                    const NotificationFolderScreen(
                      folder: NotificationFolder.archived,
                    ),
                  ),
                ),
                _SettingsOption(
                  title: 'Recently Deleted',
                  onTap: () => pushPage(
                    context,
                    const NotificationFolderScreen(
                      folder: NotificationFolder.deleted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({
    required this.title,
    required this.description,
    required this.items,
  });

  final String title;
  final String description;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 10),
      Text(description, style: TextStyle(color: AppColors.muted, fontSize: 13)),
      const SizedBox(height: 10),
      surfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            for (var index = 0; index < items.length; index++) ...[
              if (index > 0) const Divider(height: 1),
              items[index],
            ],
          ],
        ),
      ),
    ],
  );
}

class _SettingsOption extends StatelessWidget {
  const _SettingsOption({required this.title, this.trailing, this.onTap});

  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 50,
    child: InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 14))),
          trailing ??
              Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
        ],
      ),
    ),
  );
}
