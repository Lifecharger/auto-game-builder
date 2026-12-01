import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'drive_service.dart' show ServerConnection;

/// Sign in with Apple (App Store 4.8: an app that offers Google sign-in also
/// offers Apple's). It does for an Apple ID what Google sign-in does for a
/// Google account: keeps the list of AGB servers you connected to, so a new
/// iPhone finds them again.
///
/// Apple has no Drive, so the list lives on the Lifecharger accounts server
/// (worker `lifecharger-accounts`, game id `agb`): the Apple identity token is
/// verified there and traded for the server's own 30-day session. Only server
/// names and addresses are stored there — never an API key.
///
/// Signing in is optional: AGB works fully without any account.
class AppleAuthService extends ChangeNotifier {
  AppleAuthService._();
  static final AppleAuthService instance = AppleAuthService._();

  static const String baseUrl = 'https://lifecharger-accounts.lifecharger.workers.dev';
  static const String gameId = 'agb';
  static const String _storageKey = 'agb_apple_session_v1';
  static const Duration _timeout = Duration(seconds: 30);
  static const Duration _refreshWithin = Duration(days: 7);
  static const FlutterSecureStorage _keychain = FlutterSecureStorage();

  String? _token;
  DateTime? _expiresAt;
  String? _email;
  bool _restored = false;

  /// iPhone, iPad and Mac builds only.
  bool get isSupported => !kIsWeb && (Platform.isIOS || Platform.isMacOS);
  bool get isSignedIn => _token != null && (_expiresAt?.isAfter(DateTime.now()) ?? false);

  /// The Apple ID e-mail (often a private relay address), when Apple shared it.
  String? get email => _email;

  /// Loads the saved session (once per launch).
  Future<void> restore() async {
    if (_restored || !isSupported) return;
    _restored = true;
    try {
      final raw = await _keychain.read(key: _storageKey);
      if (raw == null) return;
      final m = jsonDecode(raw) as Map<String, dynamic>;
      _token = m['token'] as String?;
      _expiresAt = DateTime.fromMillisecondsSinceEpoch((m['expiresAt'] as num).toInt());
      _email = m['email'] as String?;
      if (!isSignedIn) await _save(null);
      notifyListeners();
    } catch (e) {
      debugPrint('[Apple] saved session unreadable, signed out: $e');
      await _save(null);
    }
  }

  Future<void> _save(Map<String, dynamic>? server) async {
    if (server == null) {
      _token = null;
      _expiresAt = null;
      _email = null;
      await _keychain.delete(key: _storageKey);
    } else {
      _token = server['token'] as String;
      _expiresAt = DateTime.fromMillisecondsSinceEpoch((server['expiresAt'] as num).toInt());
      _email = (server['email'] as String?) ?? _email;
      await _keychain.write(
        key: _storageKey,
        value: jsonEncode({'token': _token, 'expiresAt': _expiresAt!.millisecondsSinceEpoch, 'email': _email}),
      );
    }
    notifyListeners();
  }

  static String _nonce() {
    final r = Random.secure();
    return base64UrlEncode(List<int>.generate(32, (_) => r.nextInt(256))).replaceAll('=', '');
  }

  /// Shows Apple's sheet. Null when it was cancelled (or there is no
  /// credential), else the credential with the nonce it was asked with.
  Future<(AuthorizationCredentialAppleID, String)?> _appleSheet() async {
    final raw = _nonce();
    try {
      final c = await SignInWithApple.getAppleIDCredential(
        scopes: const [AppleIDAuthorizationScopes.email],
        nonce: sha256.convert(utf8.encode(raw)).toString(),
      );
      return (c, raw);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      rethrow;
    }
  }

  /// Interactive sign-in. False when the user cancelled; throws when Apple or
  /// the accounts server refused.
  Future<bool> signIn() async {
    final sheet = await _appleSheet();
    if (sheet == null) return false;
    final (c, rawNonce) = sheet;
    final token = c.identityToken;
    if (token == null) throw StateError('Apple returned no identity token');
    final res = await http
        .post(
          Uri.parse('$baseUrl/v1/apple/session'),
          headers: const {'content-type': 'application/json'},
          body: jsonEncode({'game': gameId, 'identityToken': token, 'nonce': rawNonce}),
        )
        .timeout(_timeout);
    if (res.statusCode != 200) {
      throw StateError('accounts server answered HTTP ${res.statusCode}');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    _email = c.email ?? body['email'] as String?;
    await _save(body);
    return true;
  }

  /// The bearer token, slid forward when it ends within a week.
  Future<String?> _bearer() async {
    if (!isSignedIn) return null;
    if (_expiresAt!.difference(DateTime.now()) > _refreshWithin) return _token;
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/v1/session/refresh'),
        headers: {'authorization': 'Bearer $_token'},
      ).timeout(_timeout);
      if (res.statusCode == 200) {
        await _save(jsonDecode(res.body) as Map<String, dynamic>);
      } else if (res.statusCode == 401) {
        await _save(null);
      }
    } catch (e) {
      debugPrint('[Apple] session refresh failed, keeping the current one: $e');
    }
    return isSignedIn ? _token : null;
  }

  /// The servers saved on this Apple ID ([] when none, or signed out).
  Future<List<ServerConnection>> loadServers() async {
    final bearer = await _bearer();
    if (bearer == null) return [];
    final res = await http.get(
      Uri.parse('$baseUrl/v1/games/$gameId/save'),
      headers: {'authorization': 'Bearer $bearer'},
    ).timeout(_timeout);
    if (res.statusCode == 404) return [];
    if (res.statusCode != 200) throw StateError('server list: HTTP ${res.statusCode}');
    final list = (jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>)['servers'] as List? ?? const [];
    return [for (final s in list) ServerConnection.fromJson(Map<String, dynamic>.from(s as Map))];
  }

  /// Adds or updates [server] (matched by address) in the saved list.
  Future<void> saveServer(ServerConnection server) async {
    final bearer = await _bearer();
    if (bearer == null) return;
    final list = (await loadServers()).where((s) => s.url != server.url).toList()..add(server);
    final res = await http
        .put(
          Uri.parse('$baseUrl/v1/games/$gameId/save'),
          headers: {
            'authorization': 'Bearer $bearer',
            'content-type': 'application/json',
            // The accounts server keeps the highest-progress copy; a server
            // list has no progress, so every write is the newest one.
            'x-save-score': '${DateTime.now().millisecondsSinceEpoch ~/ 1000}',
            'x-save-run': '0',
            'x-save-force': '1',
          },
          body: jsonEncode({'servers': [for (final s in list) s.toJson()]}),
        )
        .timeout(_timeout);
    if (res.statusCode != 200) throw StateError('saving the server list: HTTP ${res.statusCode}');
  }

  /// In-app account deletion (App Store 5.1.1(v)): asks Apple once more for
  /// an authorization code so the grant is revoked, deletes everything the
  /// accounts server holds for this Apple ID, then signs out. False when the
  /// user cancelled Apple's sheet.
  Future<bool> deleteAccount() async {
    final bearer = await _bearer();
    if (bearer == null) {
      await _save(null);
      return true;
    }
    String? code;
    try {
      final sheet = await _appleSheet();
      if (sheet == null) return false;
      code = sheet.$1.authorizationCode;
    } catch (e) {
      // Deletion must not depend on Apple's sheet: delete without revoking.
      debugPrint('[Apple] re-auth for deletion failed, deleting anyway: $e');
    }
    final res = await http
        .delete(
          Uri.parse('$baseUrl/v1/me'),
          headers: {'authorization': 'Bearer $bearer', 'content-type': 'application/json'},
          body: jsonEncode({if (code != null) 'authorizationCode': code}),
        )
        .timeout(_timeout);
    if (res.statusCode != 200) throw StateError('account deletion: HTTP ${res.statusCode}');
    await _save(null);
    return true;
  }

  /// Forgets the session on this device (the saved list stays on the server).
  Future<void> signOut() => _save(null);
}
