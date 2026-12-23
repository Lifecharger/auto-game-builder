import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../l10n/app_localizations.dart';
import '../utils/l10n_labels.dart';
import 'app_toast.dart';

class AppBuildCard extends StatefulWidget {
  final int appId;
  final String appType;
  final Map<String, dynamic>? initialDeployStatus;
  final VoidCallback onDataReload;

  const AppBuildCard({
    super.key,
    required this.appId,
    required this.appType,
    this.initialDeployStatus,
    required this.onDataReload,
  });

  @override
  State<AppBuildCard> createState() => _AppBuildCardState();
}

class _AppBuildCardState extends State<AppBuildCard> {
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  Map<String, dynamic>? _deployStatus;
  bool _deploying = false;
  int _deployPollGeneration = 0;

  /// A start / stop / retry request is on its way: its button is off, so a
  /// second tap can't send it twice.
  bool _busy = false;

  /// The last status poll got no answer (shown next to the last known step).
  bool _pollFailed = false;

  static bool _isRunning(Map<String, dynamic>? status) {
    final phase = status?['phase'] ?? 'none';
    return phase != 'none' && phase != 'done' && phase != 'failed';
  }

  String _buildTarget = 'aab';
  bool _uploadAfterBuild = false;
  String _buildTrack = 'internal';

  /// Targets the server can build for this app, in server order
  /// (`key` → `label`). Fetched from `GET /api/apps/{id}/build-targets` so the
  /// chips always match what the deploy engine actually supports.
  List<MapEntry<String, String>> _targets = const [];
  bool _targetsLoading = true;
  String? _targetsError;

  static const _tracks = {'internal', 'alpha', 'beta', 'production'};

  /// Icon per build-target key; labels come from the server.
  static const Map<String, IconData> _targetIcons = {
    'apk': Icons.phone_android,
    'aab': Icons.inventory_2,
    'exe': Icons.desktop_windows,
    'windows': Icons.desktop_windows,
    'web': Icons.web,
    'ios': Icons.phone_iphone,
    'dual': Icons.devices,
    'linux': Icons.computer,
    'debug': Icons.bug_report,
  };

  bool get _supportsUpload =>
      _buildTarget == 'aab' || _buildTarget == 'ios' || _buildTarget == 'dual';

  String _uploadLabel(AppLocalizations l10n) {
    if (_buildTarget == 'dual') return l10n.uploadToBothStores;
    if (_buildTarget == 'ios') return l10n.uploadToAppStore;
    return l10n.uploadToGooglePlay;
  }

  @override
  void initState() {
    super.initState();
    _deployStatus = widget.initialDeployStatus;
    if (_isRunning(_deployStatus)) {
      _deploying = true;
      _pollDeployStatus();
    }
    _loadTargetsAndPrefs();
  }

  @override
  void didUpdateWidget(AppBuildCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appType != widget.appType) {
      _loadTargetsAndPrefs();
    }
    // Null means the page could not read the status, not "no build". While a
    // build is being followed here, the poll is newer than the page's copy.
    final incoming = widget.initialDeployStatus;
    if (oldWidget.initialDeployStatus != incoming &&
        incoming != null &&
        !_deploying &&
        !_busy) {
      _deployStatus = incoming;
      if (_isRunning(incoming)) {
        _deploying = true;
        _pollDeployStatus();
      }
    }
  }

  Future<void> _loadTargetsAndPrefs() async {
    setState(() {
      _targetsLoading = true;
      _targetsError = null;
    });
    final result = await ApiService.getBuildTargets(widget.appId);
    if (!mounted) return;
    if (!result.ok) {
      setState(() {
        _targetsLoading = false;
        _targetsError = result.error ?? l10n.couldNotLoadBuildTargets;
      });
      return;
    }
    final raw = result.data?['targets'];
    final targets = <MapEntry<String, String>>[];
    if (raw is Map) {
      raw.forEach((k, v) => targets.add(MapEntry(k.toString(), v.toString())));
    }
    setState(() {
      _targets = targets;
      _targetsLoading = false;
    });
    await _loadBuildPrefs();
  }

  Future<void> _loadBuildPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final target = prefs.getString('build_target_${widget.appId}');
    final upload = prefs.getBool('build_upload_${widget.appId}');
    final track = prefs.getString('build_track_${widget.appId}');
    if (mounted) {
      // A saved target can belong to the app's previous engine (e.g. a Godot
      // project ported to Unity keeps 'windows'), which the server rejects as
      // an invalid target. Fall back to the first server target when it no
      // longer applies.
      final targetIsValid =
          target != null && _targets.any((t) => t.key == target);
      setState(() {
        if (targetIsValid) {
          _buildTarget = target;
        } else if (_targets.isNotEmpty &&
            !_targets.any((t) => t.key == _buildTarget)) {
          _buildTarget = _targets.first.key;
        }
        if (upload != null) _uploadAfterBuild = upload;
        if (_tracks.contains(track)) _buildTrack = track!;
      });
    }
  }

  Future<void> _saveBuildPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('build_target_${widget.appId}', _buildTarget);
    prefs.setBool('build_upload_${widget.appId}', _uploadAfterBuild);
    prefs.setString('build_track_${widget.appId}', _buildTrack);
  }

  Future<void> _startBuild() async {
    if (_busy) return;
    // Confirm before production deploy
    final isProd = _buildTrack == 'production';
    final isUpload = _uploadAfterBuild && _supportsUpload;
    if (isProd && isUpload) {
      final confirm = await showDialog<bool>(
        context: context,
        builder:
            (ctx) => AlertDialog(
              backgroundColor: AppColors.bgCard,
              icon: Icon(Icons.warning_amber, size: 40, color: AppColors.error),
              title: Text(l10n.deployToProductionTitle),
              content: Text(
                _buildTarget == 'dual'
                    ? l10n.deployToBothStoresBody
                    : l10n.deployToProductionBody,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                  ),
                  child: Text(l10n.deployToProduction),
                ),
              ],
            ),
      );
      if (confirm != true || !mounted) return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _busy = true);
    final result = await ApiService.deployApp(
      widget.appId,
      track: _buildTrack,
      buildTarget: _buildTarget,
      upload: _uploadAfterBuild && _supportsUpload,
    );
    if (!mounted) return;
    AppToast.of(
      context,
    ).show(result.ok ? result.data! : result.error!, error: !result.ok);
    setState(() => _busy = false);
    if (result.ok) _follow('queued');
  }

  /// Shows a build or upload as running from the first moment and polls it.
  void _follow(String phase) {
    setState(() {
      _deploying = true;
      _pollFailed = false;
      _deployStatus = {
        ...?_deployStatus,
        'phase': phase,
        'message': '',
      };
    });
    _pollDeployStatus();
  }

  Future<void> _pollDeployStatus() async {
    final myGeneration = ++_deployPollGeneration;
    bool current() =>
        _deploying && mounted && myGeneration == _deployPollGeneration;
    while (current()) {
      await Future.delayed(const Duration(seconds: 3));
      if (!current()) return;
      final result = await ApiService.getDeployStatus(widget.appId);
      if (!current()) return;
      if (!result.ok) {
        // No answer says nothing about the build: keep the last known step
        // and ask again.
        setState(() => _pollFailed = true);
        continue;
      }
      final status = result.data;
      setState(() {
        _pollFailed = false;
        _deployStatus = status;
        _deploying = _isRunning(status);
      });
      if (status?['phase'] == 'done') widget.onDataReload();
    }
  }

  Future<void> _cancelBuild() async {
    if (_busy) return;
    HapticFeedback.mediumImpact();
    setState(() => _busy = true);
    final result = await ApiService.cancelDeploy(widget.appId);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result.ok) {
        _deploying = false;
        _deployStatus = {'phase': 'failed', 'message': l10n.buildCancelled};
      }
    });
    AppToast.of(context).show(
      result.ok ? l10n.buildCancelled : result.error ?? l10n.failed,
      error: !result.ok,
    );
  }

  Future<void> _retryUpload() async {
    if (_busy) return;
    final last = _deployStatus?['track'];
    final track = _tracks.contains(last) ? last as String : 'internal';
    setState(() => _busy = true);
    final result = await ApiService.retryUpload(widget.appId, track);
    if (!mounted) return;
    setState(() => _busy = false);
    AppToast.of(context).show(
      result.ok
          ? l10n.reuploadStarted
          : result.error ?? l10n.failedToStartReupload,
      error: !result.ok,
    );
    if (result.ok) _follow('uploading');
  }

  @override
  Widget build(BuildContext context) {
    final phase = (_deployStatus?['phase'] ?? 'none').toString();
    final message = (_deployStatus?['message'] ?? '').toString();
    final isActive = _deploying && _isRunning(_deployStatus);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.build_circle, color: AppColors.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.buildAndDeploy,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Build target chips
            Text(
              l10n.buildTarget,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 8),
            if (_targetsLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else if (_targetsError != null)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _targetsError!,
                      style: TextStyle(fontSize: 12, color: AppColors.error),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _loadTargetsAndPrefs,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: Text(l10n.retry),
                  ),
                ],
              )
            else if (_targets.isEmpty)
              Text(
                l10n.noBuildTargetsFor(widget.appType),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    _targets.map((t) {
                      final key = t.key;
                      final label = t.value;
                      final selected = _buildTarget == key;
                      final disabled = isActive && !selected;
                      return GestureDetector(
                        onTap:
                            isActive
                                ? null
                                : () {
                                  setState(() => _buildTarget = key);
                                  _saveBuildPrefs();
                                },
                        child: AnimatedOpacity(
                          opacity: disabled ? 0.35 : 1.0,
                          duration: const Duration(milliseconds: 150),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  selected
                                      ? AppColors.accent.withValues(alpha: 0.25)
                                      : AppColors.bgDark,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color:
                                    selected
                                        ? AppColors.accent
                                        : Colors.grey.shade700,
                                width: selected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _targetIcons[key] ?? Icons.build,
                                  size: 16,
                                  color:
                                      selected
                                          ? AppColors.accent
                                          : Colors.grey.shade400,
                                ),
                                const SizedBox(width: 6),
                                Flexible(child: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color:
                                        selected
                                            ? AppColors.accent
                                            : Colors.grey.shade300,
                                    fontWeight:
                                        selected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                  ),
                                )),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
              ),
            const SizedBox(height: 14),

            // Upload toggle
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap:
                  !_supportsUpload || isActive
                      ? null
                      : () {
                        setState(() => _uploadAfterBuild = !_uploadAfterBuild);
                        _saveBuildPrefs();
                      },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Checkbox(
                      value: _uploadAfterBuild && _supportsUpload,
                      onChanged:
                          !_supportsUpload || isActive
                              ? null
                              : (v) {
                                setState(() => _uploadAfterBuild = v ?? false);
                                _saveBuildPrefs();
                              },
                      activeColor: AppColors.accent,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _uploadLabel(l10n),
                        style: TextStyle(
                          fontSize: 13,
                          color:
                              _supportsUpload
                                  ? Colors.grey.shade200
                                  : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Track selector (only when upload is on)
            if (_uploadAfterBuild && _supportsUpload) ...[
              const SizedBox(height: 10),
              AnimatedOpacity(
                opacity: isActive ? 0.4 : 1.0,
                duration: const Duration(milliseconds: 150),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: 'internal',
                        label: Text(l10n.trackInternal),
                      ),
                      ButtonSegment(
                        value: 'alpha',
                        label: Text(l10n.trackAlpha),
                      ),
                      ButtonSegment(value: 'beta', label: Text(l10n.trackBeta)),
                      ButtonSegment(
                        value: 'production',
                        label: Text(l10n.trackProd),
                      ),
                    ],
                    selected: {_buildTrack},
                    onSelectionChanged:
                        isActive
                            ? null
                            : (set) {
                              setState(() => _buildTrack = set.first);
                              _saveBuildPrefs();
                            },
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((
                        states,
                      ) {
                        if (states.contains(WidgetState.selected)) {
                          return AppColors.accent.withValues(alpha: 0.3);
                        }
                        return AppColors.bgDark;
                      }),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ),
              if (_buildTrack == 'production')
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    l10n.warningPublishesToAll,
                    style: TextStyle(color: AppColors.error, fontSize: 11),
                  ),
                ),
            ],
            const SizedBox(height: 14),

            // Build button
            if (!isActive)
              SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton.icon(
                  onPressed:
                      _busy || _targetsLoading || _targets.isEmpty
                          ? null
                          : () => _startBuild(),
                  icon: const Icon(Icons.rocket_launch, size: 18),
                  label: Text(
                    _uploadAfterBuild && _supportsUpload
                        ? l10n.buildAndDeploy
                        : l10n.build,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        _buildTrack == 'production' &&
                                _uploadAfterBuild &&
                                _supportsUpload
                            ? AppColors.error
                            : AppColors.accent,
                  ),
                ),
              ),

            // Status: Active build
            if (isActive) ...[
              LinearProgressIndicator(
                color: AppColors.accent,
                backgroundColor: AppColors.bgDark,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      [
                        deployPhaseLabel(l10n, phase),
                        if (_pollFailed)
                          l10n.deployStatusUnreachable
                        else if (message.isNotEmpty)
                          message,
                      ].join(': '),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade300,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: _busy ? null : _cancelBuild,
                    icon: const Icon(Icons.stop_circle_outlined, size: 16),
                    label: Text(l10n.stop),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
                ],
              ),
            ],

            // Status: Done
            if (!isActive && phase == 'done') ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.check_circle, color: AppColors.success, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      message,
                      style: TextStyle(fontSize: 13, color: AppColors.success),
                    ),
                  ),
                ],
              ),
            ],

            // Status: Failed
            if (!isActive && phase == 'failed') ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.error, color: AppColors.error, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      message,
                      style: TextStyle(fontSize: 13, color: AppColors.error),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // gorev #289: iki dugme dar ekranda/uzun cevirilerde satirdan tasiyordu
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: _busy ? null : _retryUpload,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(l10n.retryUpload),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.warning.withValues(alpha: 0.2),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder:
                            (ctx) => AlertDialog(
                              backgroundColor: AppColors.bgCard,
                              icon: Icon(
                                Icons.replay,
                                color: AppColors.warning,
                              ),
                              title: Text(l10n.rebuildTitle),
                              content: Text(l10n.rebuildBody),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: Text(l10n.cancel),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: Text(l10n.rebuild),
                                ),
                              ],
                            ),
                      );
                      if (confirm == true) _startBuild();
                    },
                    icon: const Icon(Icons.replay, size: 18),
                    label: Text(l10n.rebuild),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
