import 'package:flutter/material.dart';

import 'services/local_reminder_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final LocalReminderService _reminderService = LocalReminderService();

  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _isLoading = true;
  String _statusMessage = 'Local schedule active (offline mode).';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final notif = await _reminderService.getSetting('notifications_enabled');
      final sound = await _reminderService.getSetting('sound_enabled');
      final vibration = await _reminderService.getSetting('vibration_enabled');

      final notifEnabled = notif == null ? true : notif == 'true';
      final soundEnabled = sound == null ? true : sound == 'true';
      final vibrationEnabled = vibration == null ? true : vibration == 'true';

      final message = await _reminderService.safeScheduleStatusMessage(
        notificationsEnabled: notifEnabled,
      );

      if (!mounted) return;
      setState(() {
        _notificationsEnabled = notifEnabled;
        _soundEnabled = soundEnabled;
        _vibrationEnabled = vibrationEnabled;
        _statusMessage = message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _statusMessage = 'Settings running with default offline preferences.';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateSetting(String key, bool value) async {
    setState(() {
      if (key == 'notifications_enabled') {
        _notificationsEnabled = value;
      } else if (key == 'sound_enabled') {
        _soundEnabled = value;
      } else if (key == 'vibration_enabled') {
        _vibrationEnabled = value;
      }
    });

    await _reminderService.saveSetting(key, value.toString());

    if (key == 'notifications_enabled') {
      final message = await _reminderService.safeScheduleStatusMessage(
        notificationsEnabled: value,
      );
      if (!mounted) return;
      setState(() {
        _statusMessage = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Notification Preferences',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        activeThumbColor: Colors.green,
                        title: const Text(
                          'Push Notifications',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(_statusMessage),
                        value: _notificationsEnabled,
                        onChanged: (bool value) =>
                            _updateSetting('notifications_enabled', value),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      SwitchListTile(
                        activeThumbColor: Colors.green,
                        title: const Text(
                          'Sound',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text('Play sound with notifications'),
                        value: _soundEnabled,
                        onChanged: _notificationsEnabled
                            ? (bool value) =>
                                _updateSetting('sound_enabled', value)
                            : null,
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      SwitchListTile(
                        activeThumbColor: Colors.green,
                        title: const Text(
                          'Vibration',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text('Vibrate on reminder alerts'),
                        value: _vibrationEnabled,
                        onChanged: _notificationsEnabled
                            ? (bool value) =>
                                _updateSetting('vibration_enabled', value)
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'About Application',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      const ListTile(
                        leading: Icon(Icons.info_outline, color: Colors.green),
                        title: Text('App Version'),
                        subtitle: Text('1.0.0 (University MAD Project)'),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(
                          Icons.privacy_tip_outlined,
                          color: Colors.green,
                        ),
                        title: const Text('Data & Privacy'),
                        subtitle:
                            const Text('All data stored locally on device'),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'MediReminder uses 100% offline local SQLite storage.',
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}