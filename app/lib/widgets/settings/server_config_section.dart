import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme.dart';
import '../../l10n/app_localizations.dart';
import '../app_toast.dart';

/// Editor card for the desktop server's `settings.json` file.
///
/// Owns its controller map + edit/save/dispose lifecycle. The parent
/// supplies the parsed map (and the on-disk path); after a successful
/// save the widget rewrites the file and invokes [onReload] so the
/// parent can refresh other UI that consumes the same map.
class ServerConfigSection extends StatefulWidget {
  final Map<String, dynamic>? serverSettings;
  final String? settingsPath;
  final VoidCallback onReload;

  const ServerConfigSection({
    super.key,
    required this.serverSettings,
    required this.settingsPath,
    required this.onReload,
  });

  @override
  State<ServerConfigSection> createState() => _ServerConfigSectionState();
}

class _ServerConfigSectionState extends State<ServerConfigSection> {
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  final Map<String, TextEditingController> _controllers = {};
  bool _editing = false;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    HapticFeedback.lightImpact();
    final path = widget.settingsPath;
    final settings = widget.serverSettings;
    if (path == null || settings == null) return;

    try {
      final file = File(path);
      // The server writes this file too: apply only what was edited here to
      // what is on disk now, not to the copy this card opened with.
      final fresh =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      for (final entry in _controllers.entries) {
        final dot = entry.key.indexOf('.');
        final name = entry.key.substring(dot + 1);
        final shown = settings[entry.key.substring(0, dot)];
        final section = fresh[entry.key.substring(0, dot)];
        if (shown is! Map<String, dynamic> ||
            section is! Map<String, dynamic>) {
          continue;
        }
        final before = shown[name];
        final val = entry.value.text.trim();
        if (val == '${before ?? ''}'.trim()) continue;
        final Object? next = switch (before) {
          bool() => val.toLowerCase() == 'true',
          int() => int.tryParse(val) ?? before,
          _ => val,
        };
        section[name] = next;
        shown[name] = next;
      }
      const encoder = JsonEncoder.withIndent('  ');
      final temp = File('$path.app.tmp');
      await temp.writeAsString(encoder.convert(fresh), flush: true);
      await temp.rename(path);
      if (!mounted) return;
      setState(() => _editing = false);
      AppToast.of(context).show(l10n.settingsSavedRestart);
    } catch (e) {
      if (!mounted) return;
      AppToast.of(context).show(l10n.failedToSave(e), error: true);
    }
  }

  Map<String, String> get _sectionLabels => {
    'paths': l10n.sectionPaths,
    'ai_agents': l10n.sectionAiAgents,
    'engines': l10n.sectionGameEngines,
    'system': l10n.sectionSystemTools,
    'cloudflare': 'Cloudflare',
    'developer': l10n.developer,
    'server': l10n.server,
    'services': l10n.sectionServices,
  };

  static const Map<String, IconData> _fieldIcons = {
    'projects_root': Icons.folder,
    'keys_dir': Icons.key,
    'tools_dir': Icons.build,
    'service_account_key': Icons.vpn_key,
    'claude_path': Icons.smart_toy,
    'gemini_path': Icons.smart_toy,
    'codex_path': Icons.smart_toy,
    'aider_path': Icons.smart_toy,
    'flutter_path': Icons.flutter_dash,
    'godot_path': Icons.videogame_asset,
    'unity_path': Icons.threed_rotation,
    'bash_path': Icons.terminal,
    'cloudflared_path': Icons.cloud,
    'npx_path': Icons.code,
    'tunnel_enabled': Icons.router,
    'kv_namespace_id': Icons.storage,
    'account_id': Icons.account_box,
    'worker_url': Icons.link,
    'developer_name': Icons.person,
    'host': Icons.dns,
    'port': Icons.numbers,
    'ollama_url': Icons.psychology,
  };

  Widget _buildField(String section, String key, dynamic value) {
    final fullKey = '$section.$key';
    if (!_controllers.containsKey(fullKey)) {
      _controllers[fullKey] = TextEditingController(text: '${value ?? ''}');
    }
    final controller = _controllers[fullKey]!;
    if (!_editing) {
      controller.text = '${value ?? ''}';
    }
    final icon = _fieldIcons[key] ?? Icons.settings;
    final label = key
        .replaceAll('_', ' ')
        .replaceAllMapped(
          RegExp(r'(^|\s)(\w)'),
          (m) => '${m[1]}${m[2]!.toUpperCase()}',
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: controller,
        readOnly: !_editing,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          isDense: true,
          filled: !_editing,
          fillColor: _editing ? null : Colors.grey.withAlpha(15),
        ),
        style: TextStyle(
          fontSize: 13,
          color: _editing ? Colors.white : Colors.grey.shade400,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.serverSettings;
    if (settings == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.settings_applications, color: AppColors.warning),
                  SizedBox(width: 8),
                  Flexible(child: Text(
                    l10n.serverConfiguration,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  )),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.settingsJsonNotFound,
                style: TextStyle(color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
      );
    }

    final sections = <Widget>[];
    for (final sectionKey in _sectionLabels.keys) {
      final sectionData = settings[sectionKey];
      if (sectionData is! Map<String, dynamic> || sectionData.isEmpty) continue;

      sections.add(
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text(
            _sectionLabels[sectionKey]!,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.accent,
              letterSpacing: 1,
            ),
          ),
        ),
      );

      for (final entry in sectionData.entries) {
        // Nested values cannot be edited as one line of text.
        if (entry.value is Map || entry.value is List) continue;
        sections.add(_buildField(sectionKey, entry.key, entry.value));
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.settings_applications, color: AppColors.warning),
                SizedBox(width: 8),
                Flexible(child: Text(
                  l10n.serverConfiguration,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                )),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.settingsJsonRestartNote,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
            ...sections,
            const SizedBox(height: 8),
            Row(
              children: [
                if (!_editing)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _editing = true),
                      icon: const Icon(Icons.edit, size: 18),
                      label: Text(l10n.edit),
                    ),
                  ),
                if (_editing) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        widget.onReload();
                        setState(() => _editing = false);
                      },
                      icon: const Icon(Icons.close, size: 18),
                      label: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save, size: 18),
                      label: Text(l10n.save),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                IconButton(
                  onPressed: widget.onReload,
                  icon: const Icon(Icons.refresh, size: 20),
                  tooltip: l10n.reload,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
