import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';

import '../models/report_model.dart';
import '../services/api_service.dart';
import '../services/app_state.dart';
import '../services/user_session.dart';
import '../theme.dart';
import '../l10n/app_localizations.dart';
import '../utils/l10n_labels.dart';
import '../widgets/app_toast.dart';

/// In-game bug reports / suggestions. Lives in the Reports & Logs tab. Reports
/// are pulled by the server from the game-reports worker; here they can be read,
/// their screenshots viewed, and closed (or reopened / deleted).
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  static const _myTabIndex = 2;

  String _filter = 'open'; // open | closed | all | games | robots
  bool _loading = true;
  String? _error;
  List<ReportModel> _reports = const [];
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _load();
    _pollTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      if (context.read<AppState>().activeTabIndex != _myTabIndex) return;
      _load(silent: true);
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent)
      setState(() {
        _loading = true;
        _error = null;
      });
    final asked = _filter;
    final result = await ApiService.getReports(
      status: (asked == 'all' || asked == 'games') ? null : asked,
    );
    // Another filter was chosen while this answer was on its way.
    if (!mounted || asked != _filter) return;
    if (result.ok) {
      setState(() {
        _reports =
            result.data!
                .whereType<Map<String, dynamic>>()
                .map(ReportModel.fromJson)
                .toList();
        _loading = false;
        _error = null;
      });
    } else if (!silent) {
      setState(() {
        _loading = false;
        _error = result.error;
      });
    }
  }

  Future<void> _pullNow() async {
    final messenger = AppToast.of(context);
    final result = await ApiService.pullReportsNow();
    if (!mounted) return;
    if (result.ok) {
      messenger.show(
        result.data! > 0
            ? l10n.newReportsCount(result.data!)
            : l10n.noNewReports,
      );
      await _load(silent: true);
    } else {
      messenger.show(result.error ?? l10n.pullFailed, error: true);
    }
  }

  Future<void> _setStatus(ReportModel r, String status) async {
    final messenger = AppToast.of(context);
    final result = await ApiService.updateReport(r.id, {'status': status});
    if (!mounted) return;
    if (result.ok) {
      await _load(silent: true);
    } else {
      messenger.show(result.error ?? l10n.updateFailed, error: true);
    }
  }

  Future<void> _delete(ReportModel r) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(l10n.deleteReportTitle),
            content: Text(l10n.deleteReportBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.error),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.delete),
              ),
            ],
          ),
    );
    if (confirm != true || !mounted) return;
    final messenger = AppToast.of(context);
    final result = await ApiService.deleteReport(r.id);
    if (!mounted) return;
    if (result.ok) {
      await _load(silent: true);
    } else {
      messenger.show(result.error ?? l10n.deleteFailed, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [_toolbar(), Expanded(child: _body())]);
  }

  Widget _toolbar() {
    return Material(
      color: AppColors.bgCard,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _mainFilters(),
            FilterChip(
              key: const Key('reports_filter_robots'),
              avatar: const Icon(Icons.smart_toy_outlined, size: 16),
              label: Text(l10n.filterRobots, style: const TextStyle(fontSize: 12)),
              showCheckmark: false,
              selected: _filter == 'robots',
              onSelected: (on) => _setFilter(on ? 'robots' : 'open'),
            ),
          ],
        ),
      ),
    );
  }

  void _setFilter(String filter) {
    setState(() {
      _filter = filter;
      _reports = const [];
    });
    _load();
  }

  Widget _mainFilters() {
    return Row(
        children: [
          Expanded(
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              emptySelectionAllowed: true, // the Robots chip is chosen instead
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: [
                ButtonSegment(value: 'open', label: Text(l10n.filterOpen)),
                ButtonSegment(value: 'closed', label: Text(l10n.filterClosed)),
                ButtonSegment(value: 'all', label: Text(l10n.filterAll)),
                ButtonSegment(value: 'games', label: Text(l10n.filterGameRequests)),
              ],
              selected: {if (_filter != 'robots') _filter},
              onSelectionChanged: (s) {
                if (s.isNotEmpty) _setFilter(s.first);
              },
            ),
          ),
          AdminOnly(
            child: IconButton(
              tooltip: l10n.pullNow,
              icon: const Icon(Icons.cloud_download_outlined),
              onPressed: _pullNow,
            ),
          ),
        ],
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return _centered(Icons.error_outline, _error!, action: () => _load());
    }
    if (_filter == 'games') return _gameRequestsBody();
    if (_reports.isEmpty) {
      return _centered(
        Icons.inbox_outlined,
        _filter == 'open' ? l10n.noOpenReports : l10n.noReportsHere,
      );
    }
    return RefreshIndicator(
      onRefresh: () => _load(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _reports.length,
        itemBuilder:
            (_, i) => _ReportCard(
              report: _reports[i],
              onClose: () => _setStatus(_reports[i], 'closed'),
              onReopen: () => _setStatus(_reports[i], 'open'),
              onDelete: () => _delete(_reports[i]),
            ),
      ),
    );
  }

  /// "Games" view: what players asked to be added, per app, most-wanted first.
  Widget _gameRequestsBody() {
    final tallies = tallyGameRequests(_reports);
    if (tallies.isEmpty) {
      return _centered(Icons.casino_outlined, l10n.gameRequestsEmpty);
    }
    return RefreshIndicator(
      onRefresh: () => _load(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: tallies.length,
        itemBuilder: (_, i) => _GameRequestCard(tally: tallies[i]),
      ),
    );
  }

  Widget _centered(IconData icon, String text, {VoidCallback? action}) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: action, child: Text(l10n.retry)),
          ],
        ],
      ),
    );
  }
}

/// One app's game requests: a bar per requested game, then what players wrote.
class _GameRequestCard extends StatelessWidget {
  final GameRequestTally tally;
  const _GameRequestCard({required this.tally});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final top = tally.votes.isEmpty ? 1 : tally.votes.first.value;
    return Card(
      color: AppColors.bgCard,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.casino_outlined, size: 18, color: AppColors.success),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(tally.app,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis),
                ),
                Text(l10n.gameRequestsSenders(tally.senders),
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 10),
            for (final v in tally.votes)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(gameIdLabel(v.key), overflow: TextOverflow.ellipsis),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: v.value / top,
                          minHeight: 8,
                          color: AppColors.success,
                          backgroundColor: Colors.white10,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 36,
                      child: Text('${v.value}', textAlign: TextAlign.right),
                    ),
                  ],
                ),
              ),
            if (tally.notes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(l10n.gameRequestsNotes,
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 4),
              for (final n in tally.notes.take(8))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text('“$n”',
                      style: const TextStyle(fontStyle: FontStyle.italic)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Links a report card opens (public so a test can read them).
class ReportCardLinks {
  const ReportCardLinks._();

  /// `mailto:` link that answers [report]: subject + the report quoted.
  static Uri replyUri(ReportModel report, String subject) {
    final quoted = report.message
        .split('\n')
        .map((line) => '> $line')
        .join('\n');
    return Uri(
      scheme: 'mailto',
      path: report.contactEmail,
      query:
          'subject=${Uri.encodeComponent(subject)}'
          '&body=${Uri.encodeComponent('\n\n$quoted\n')}',
    );
  }
}

class _ReportCard extends StatelessWidget {
  final ReportModel report;
  final VoidCallback onClose;
  final VoidCallback onReopen;
  final VoidCallback onDelete;

  const _ReportCard({
    required this.report,
    required this.onClose,
    required this.onReopen,
    required this.onDelete,
  });

  ({IconData icon, Color color, String label}) _catOf(AppLocalizations l10n) {
    switch (report.category) {
      case 'bug':
        return (
          icon: Icons.bug_report,
          color: AppColors.error,
          label: l10n.categoryBug,
        );
      case 'suggestion':
        return (
          icon: Icons.lightbulb_outline,
          color: AppColors.warning,
          label: l10n.categorySuggestion,
        );
      case 'game_request':
        return (
          icon: Icons.casino_outlined,
          color: AppColors.success,
          label: l10n.categoryGameRequest,
        );
      default:
        return (
          icon: Icons.chat_bubble_outline,
          color: AppColors.info,
          label: l10n.categoryOther,
        );
    }
  }

  Widget _deviceInfo() {
    final device = report.deviceLabel;
    final os = report.osLabel;
    if (device.isEmpty && os.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Icon(Icons.smartphone, size: 13, color: Colors.grey),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              [
                if (device.isNotEmpty) device,
                if (os.isNotEmpty) os,
              ].join('  ·  '),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  /// The reporter's reply address with a Reply button (opens the mail app
  /// with the address, a subject naming the app and the report quoted).
  /// Nothing when the reporter stayed anonymous.
  Widget _contact(BuildContext context, AppLocalizations l10n) {
    final email = report.contactEmail;
    if (email.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(Icons.mail_outline, size: 14, color: AppColors.info),
          const SizedBox(width: 4),
          Expanded(
            child: SelectableText(
              email,
              key: Key('report_email_${report.id}'),
              maxLines: 1,
              style: TextStyle(color: AppColors.info, fontSize: 12),
            ),
          ),
          TextButton.icon(
            key: Key('report_reply_${report.id}'),
            onPressed: () async {
              final toast = AppToast.of(context);
              var opened = false;
              try {
                opened = await launchUrl(
                  ReportCardLinks.replyUri(
                    report,
                    l10n.reportReplySubject(report.appLabel),
                  ),
                  mode: LaunchMode.externalApplication,
                );
              } catch (e) {
                debugPrint('Mail app did not open: $e');
              }
              if (!opened) toast.show(l10n.couldNotOpenLink, error: true);
            },
            icon: const Icon(Icons.reply, size: 16),
            label: Text(l10n.reportReply),
          ),
        ],
      ),
    );
  }

  String _whenOf(AppLocalizations l10n) {
    final ms = int.tryParse(report.receivedAt);
    if (ms == null || ms <= 0) return '';
    final dt = DateTime.fromMillisecondsSinceEpoch(ms).toLocal();
    final d = DateTime.now().difference(dt);
    if (d.inMinutes < 1) return l10n.timeJustNow;
    if (d.inHours < 1) return l10n.timeMinutesAgo(d.inMinutes);
    if (d.inDays < 1) return l10n.timeHoursAgo(d.inHours);
    if (d.inDays < 7) return l10n.timeDaysAgo(d.inDays);
    return shortDate(l10n, dt);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cat = _catOf(l10n);
    final closed = !report.isOpen;
    return Opacity(
      opacity: closed ? 0.6 : 1.0,
      child: Card(
        color: AppColors.bgCard,
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(cat.icon, color: cat.color, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    cat.label,
                    style: TextStyle(
                      color: cat.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      report.appLabel,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (_whenOf(l10n).isNotEmpty)
                    Text(
                      _whenOf(l10n),
                      style: const TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                ],
              ),
              if (report.isRobot || report.isTestBuild) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (report.isRobot)
                      _Tag(Icons.smart_toy_outlined, l10n.reportTagRobot, AppColors.info),
                    if (report.isTestBuild)
                      _Tag(Icons.science_outlined, l10n.reportTagTestBuild, AppColors.warning),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Text(report.message),
              if (report.shotCount > 0) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 68,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: report.shotCount,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder:
                        (_, idx) => _Thumb(reportId: report.id, index: idx),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              _contact(context, l10n),
              _deviceInfo(),
              Row(
                children: [
                  Expanded(child: Text(
                    [
                      if (report.platform.isNotEmpty) report.platform,
                      if (report.appVersion.isNotEmpty)
                        l10n.versionWithNumber(report.appVersion),
                    ].join(' · '),
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  )),
                  if (closed)
                    Flexible(
                      child: TextButton.icon(
                        onPressed: onReopen,
                        icon: const Icon(Icons.refresh, size: 16),
                        label: Text(l10n.reopen),
                      ),
                    )
                  else
                    Flexible(
                      child: TextButton.icon(
                        onPressed: onClose,
                        icon: const Icon(Icons.check_circle_outline, size: 16),
                        label: Text(l10n.close),
                      ),
                    ),
                  IconButton(
                    tooltip: l10n.delete,
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: Colors.grey,
                    ),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _Tag(this.icon, this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Flexible(child: Text(text, style: TextStyle(color: color, fontSize: 11))),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final String reportId;
  final int index;
  const _Thumb({required this.reportId, required this.index});

  @override
  Widget build(BuildContext context) {
    final url = ApiService.reportShotUrl(reportId, index);
    final headers = ApiService.authHeaders;
    return GestureDetector(
      onTap:
          () => showDialog(
            context: context,
            builder:
                (ctx) => Dialog(
                  backgroundColor: Colors.black,
                  insetPadding: const EdgeInsets.all(12),
                  child: InteractiveViewer(
                    child: Image.network(
                      url,
                      headers: headers,
                      fit: BoxFit.contain,
                      errorBuilder:
                          (_, _, _) => const Icon(
                            Icons.broken_image,
                            color: Colors.grey,
                            size: 48,
                          ),
                    ),
                  ),
                ),
          ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          url,
          headers: headers,
          width: 68,
          height: 68,
          fit: BoxFit.cover,
          errorBuilder:
              (_, _, _) => Container(
                width: 68,
                height: 68,
                color: Colors.black26,
                child: const Icon(
                  Icons.broken_image,
                  color: Colors.grey,
                  size: 20,
                ),
              ),
        ),
      ),
    );
  }
}
