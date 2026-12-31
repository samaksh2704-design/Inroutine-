import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../app/theme.dart';
import '../../core/app_controller.dart';

class SettingsScreen extends StatefulWidget {
  final InroutineController controller;

  const SettingsScreen({super.key, required this.controller});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _confirmAction(String title, String body, VoidCallback onConfirm) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              onConfirm();
              Navigator.pop(ctx);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Future<void> _showImportJsonDialog() async {
    final ctrl = TextEditingController();
    String? errorText;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Import JSON Backup'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Paste backup JSON exported from either the INROUTINE web app or mobile app. Restoring replaces your current local data.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () async {
                        final clip = await Clipboard.getData(Clipboard.kTextPlain);
                        if (clip?.text != null && clip!.text!.trim().isNotEmpty) {
                          ctrl.text = clip.text!;
                          setDialogState(() => errorText = null);
                        }
                      },
                      icon: const Icon(Icons.content_paste_rounded, size: 16),
                      label: const Text('Paste from Clipboard'),
                    ),
                  ),
                  TextField(
                    controller: ctrl,
                    minLines: 5,
                    maxLines: 10,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                    decoration: InputDecoration(
                      hintText: '{ "app": "INROUTINE", ... }',
                      errorText: errorText,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final text = ctrl.text.trim();
                if (text.isEmpty) {
                  setDialogState(() => errorText = 'Please paste a JSON backup first.');
                  return;
                }
                try {
                  final summary = await widget.controller.importJsonString(text);
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Restored backup: $summary')),
                    );
                  }
                } catch (e) {
                  setDialogState(() => errorText = e.toString().replaceFirst('FormatException: ', ''));
                }
              },
              child: const Text('Restore Backup'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const Text('Settings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: inroutineCardDecoration(context),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Icon(Icons.cloud_done_outlined, color: InroutineColors.blue, size: 22),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cloud Backup & Verified Login', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    SizedBox(height: 4),
                    Text(
                      'This mobile package runs offline-first so GitHub Actions builds cleanly right away. To connect Firebase Cloud Sync (Google, Email link, Phone OTP), follow docs/firebase-setup.md in this repo.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: inroutineCardDecoration(context),
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Dark Mode'),
                value: c.isDarkMode,
                onChanged: c.setDarkMode,
              ),
              SwitchListTile(
                title: const Text('24-Hour Time Format'),
                value: c.use24HourTime,
                onChanged: (v) => c.updatePreference(use24h: v),
              ),
              SwitchListTile(
                title: const Text('Routine Reminders'),
                value: c.routineReminders,
                onChanged: (v) => c.updatePreference(reminders: v),
              ),
              SwitchListTile(
                title: const Text('Achievement Alerts'),
                value: c.achievementAlerts,
                onChanged: (v) => c.updatePreference(achievements: v),
              ),
              SwitchListTile(
                title: const Text('Level-Up Alerts'),
                value: c.levelUpAlerts,
                onChanged: (v) => c.updatePreference(levelUps: v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: inroutineCardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Data Management', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Share.share(c.exportJsonString(), subject: 'INROUTINE Backup JSON'),
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Export / Share JSON Backup'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: c.exportJsonString()));
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copied JSON backup to clipboard')),
                    );
                  }
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copy JSON Backup'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _showImportJsonDialog,
                icon: const Icon(Icons.upload_rounded, size: 18),
                label: const Text('Import JSON Backup'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _confirmAction(
                  'Reset progression?',
                  'Clears EXP, level, completion history, and achievements while keeping routines.',
                  c.resetProgression,
                ),
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: const Text('Reset Progression'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _confirmAction(
                  'Delete all local data?',
                  'Restores INROUTINE back to a clean starter state.',
                  c.deleteAllData,
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: InroutineColors.rose),
                label: const Text('Delete All Data', style: TextStyle(color: InroutineColors.rose)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => Share.share(
            'INROUTINE — Build your routine. Earn your progress. Master your consistency.',
          ),
          icon: const Icon(Icons.share_rounded, size: 18),
          label: const Text('Share INROUTINE'),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'INROUTINE v1.0.0 · No ads · Offline-first',
            style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
          ),
        ),
      ],
    );
  }
}
