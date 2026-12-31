import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';

import '../app/services.dart';
import '../l10n/l10n.dart';

/// F11: if the student refused the notification permission, say what that
/// means and offer the phone's settings. The Home bar keeps working either
/// way, so the dialog only explains; it never blocks anything.
Future<void> explainIfNotificationsBlocked(BuildContext context) async {
  bool enabled;
  try {
    enabled = await Services.reminders.notificationsEnabled();
  } catch (_) {
    return;
  }
  if (enabled || !context.mounted) return;
  final l = context.l10n;
  final open = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.notifications_off_outlined),
      title: Text(l.notifPermTitle),
      content: Text(l.notifPermBody),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.close)),
        FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.notifOpenSettings)),
      ],
    ),
  );
  if (open == true) {
    await AppSettings.openAppSettings(type: AppSettingsType.notification);
  }
}
