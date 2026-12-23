import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';

/// Localized display labels for values that travel over the wire as stable
/// English identifiers (app status, brainstorm genre, code-check option).
/// The identifier stays English everywhere it is sent to the server; only the
/// label the user reads is translated.

String appStatusLabel(AppLocalizations l10n, String status) {
  switch (status.toLowerCase()) {
    case 'idle':
      return l10n.appStatusIdle;
    case 'queued':
      return l10n.appStatusQueued;
    case 'building':
      return l10n.appStatusBuilding;
    case 'uploading':
      return l10n.appStatusUploading;
    case 'working':
      return l10n.appStatusWorking;
    case 'fixing':
      return l10n.appStatusFixing;
    case 'deploying':
      return l10n.appStatusDeploying;
    case 'error':
      return l10n.appStatusError;
    case 'published':
      return l10n.appStatusPublished;
    default:
      return status;
  }
}

String genreLabel(AppLocalizations l10n, String genre) {
  switch (genre) {
    case '':
      return l10n.genreAny;
    case 'Puzzle':
      return l10n.genrePuzzle;
    case 'Idle/Clicker':
      return l10n.genreIdleClicker;
    case 'RPG':
      return l10n.genreRpg;
    case 'Action':
      return l10n.genreAction;
    case 'Strategy':
      return l10n.genreStrategy;
    case 'Simulation':
      return l10n.genreSimulation;
    case 'Arcade':
      return l10n.genreArcade;
    case 'Card Game':
      return l10n.genreCardGame;
    case 'Tower Defense':
      return l10n.genreTowerDefense;
    default:
      return genre;
  }
}

String codeCheckLabel(AppLocalizations l10n, String check) {
  switch (check) {
    case 'Bugs & crashes':
      return l10n.checkBugsCrashes;
    case 'Security vulnerabilities':
      return l10n.checkSecurityVulnerabilities;
    case 'Performance issues':
      return l10n.checkPerformanceIssues;
    case 'Code style':
      return l10n.checkCodeStyle;
    case 'Dead code':
      return l10n.checkDeadCode;
    case 'Error handling':
      return l10n.checkErrorHandling;
    case 'Memory leaks':
      return l10n.checkMemoryLeaks;
    default:
      return check;
  }
}

String ideaCategoryLabel(AppLocalizations l10n, String category) {
  switch (category) {
    case 'UI/UX':
      return l10n.categoryUiUx;
    case 'Performance':
      return l10n.categoryPerformance;
    case 'Features':
      return l10n.categoryFeatures;
    case 'Security':
      return l10n.categorySecurity;
    case 'Monetization':
      return l10n.categoryMonetization;
    case 'Accessibility':
      return l10n.categoryAccessibility;
    default:
      return category;
  }
}

/// The step a build or upload is in, as the server names it.
String deployPhaseLabel(AppLocalizations l10n, String phase) {
  switch (phase) {
    case 'queued':
      return l10n.phaseQueued;
    case 'waiting':
      return l10n.phaseWaiting;
    case 'versioning':
      return l10n.phasePreparing;
    case 'uploading':
      return l10n.phaseUploading;
    case 'fixing':
    case 'hang_detected':
    case 'export_failed':
      return l10n.phaseFixing;
    default:
      return l10n.phaseBuilding;
  }
}

String taskStatusLabel(AppLocalizations l10n, String status) {
  switch (status.toLowerCase()) {
    case 'pending':
      return l10n.statusPending;
    case 'in_progress':
      return l10n.statusInProgress;
    case 'completed':
    case 'done':
      return l10n.statusCompleted;
    case 'built':
      return l10n.statusBuilt;
    case 'divided':
      return l10n.statusDivided;
    case 'failed':
      return l10n.failed;
    default:
      return status;
  }
}

String taskTypeLabel(AppLocalizations l10n, String type) {
  switch (type.toLowerCase()) {
    case 'issue':
      return l10n.typeIssue;
    case 'bug':
      return l10n.typeBug;
    case 'fix':
      return l10n.typeFix;
    case 'feature':
      return l10n.typeFeature;
    case 'idea':
      return l10n.typeIdea;
    default:
      return type;
  }
}

String priorityLabel(AppLocalizations l10n, String priority) {
  switch (priority.toLowerCase()) {
    case 'urgent':
      return l10n.priorityUrgent;
    case 'high':
      return l10n.priorityHigh;
    case 'normal':
    case 'medium':
      return l10n.priorityNormal;
    case 'low':
      return l10n.priorityLow;
    default:
      return priority;
  }
}

String logLevelLabel(AppLocalizations l10n, String level) {
  switch (level.toLowerCase()) {
    case 'error':
      return l10n.levelError;
    case 'warning':
      return l10n.levelWarning;
    case 'success':
      return l10n.levelSuccess;
    case 'info':
      return l10n.levelInfo;
    default:
      return level;
  }
}

/// AI agents are product names; only "no agent" and the local one are words.
String agentName(AppLocalizations l10n, String agent) {
  switch (agent) {
    case '':
    case 'none':
      return l10n.agentNone;
    case 'local':
      return l10n.agentLocal;
    default:
      return agent[0].toUpperCase() + agent.substring(1);
  }
}

String shortDate(AppLocalizations l10n, DateTime date) =>
    DateFormat.yMMMd(l10n.localeName).format(date);

String shortDateTime(AppLocalizations l10n, DateTime date) =>
    DateFormat.yMMMd(l10n.localeName).add_Hm().format(date);

/// Upload tracks as the server names them (`last_upload_track`).
String uploadTrackLabel(AppLocalizations l10n, String track) {
  switch (track) {
    case 'internal':
      return l10n.trackInternal;
    case 'alpha':
      return l10n.trackAlpha;
    case 'beta':
      return l10n.trackBeta;
    case 'production':
      return l10n.trackProduction;
    case 'testflight_internal':
    case 'testflight_external':
      return l10n.trackTestflight;
    case 'appstore':
      return 'App Store';
    default:
      return track;
  }
}

String themeName(AppLocalizations l10n, String key, String fallback) {
  switch (key) {
    case 'navy':
      return l10n.themeNavy;
    case 'light':
      return l10n.themeLight;
    case 'pink':
      return l10n.themePink;
    default:
      return fallback;
  }
}
