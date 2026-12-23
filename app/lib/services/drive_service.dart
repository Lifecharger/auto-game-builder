import 'dart:convert';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;
import 'auth_service.dart';

/// A server connection stored in Google Drive appDataFolder.
class ServerConnection {
  final String name;
  final String url;
  final String lastConnected;

  ServerConnection({
    required this.name,
    required this.url,
    required this.lastConnected,
  });

  factory ServerConnection.fromJson(Map<String, dynamic> json) {
    return ServerConnection(
      name: json['name'] as String? ?? '',
      url: json['url'] as String? ?? '',
      lastConnected: json['lastConnected'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'url': url,
        'lastConnected': lastConnected,
      };

  /// Returns a copy with updated fields.
  ServerConnection copyWith({
    String? name,
    String? url,
    String? lastConnected,
  }) {
    return ServerConnection(
      name: name ?? this.name,
      url: url ?? this.url,
      lastConnected: lastConnected ?? this.lastConnected,
    );
  }
}

class DriveService {
  DriveService._();
  static final DriveService instance = DriveService._();

  static const String _fileName = 'servers.json';
  static const String _driveApiBase = 'https://www.googleapis.com/drive/v3';
  static const String _driveUploadBase =
      'https://www.googleapis.com/upload/drive/v3';

  static const Duration _timeout = Duration(seconds: 15);

  /// Stands in for the signed-in Google account in a test.
  @visibleForTesting
  static Map<String, String>? headersForTest;

  /// Google's headers for the signed-in account. Throws when there is no
  /// usable session: "could not ask" must never read as "nothing saved".
  Future<Map<String, String>> _headers() async {
    if (headersForTest != null) return headersForTest!;
    final headers = await AuthService.instance.getAuthHeaders().timeout(
      _timeout,
    );
    if (headers == null) throw StateError('no Google session');
    return headers;
  }

  /// Load all saved servers from Drive's appDataFolder: empty when none was
  /// saved yet, throws when Drive could not be read.
  Future<List<ServerConnection>> loadServers() async {
    final headers = await _headers();
    final fileId = await _findFileId(headers);
    if (fileId == null) return [];
    final data = jsonDecode(await _downloadFile(fileId, headers));
    final list = data is Map ? data['servers'] : null;
    return [
      for (final e in list is List ? list : const [])
        if (e is Map) ServerConnection.fromJson(Map<String, dynamic>.from(e)),
    ];
  }

  /// Add or update a server (matched by URL).
  Future<void> saveServer(ServerConnection server) async {
    final servers = await loadServers();

    // Replace existing entry with same URL, or add new
    final index = servers.indexWhere((s) => s.url == server.url);
    if (index >= 0) {
      servers[index] = server;
    } else {
      servers.add(server);
    }

    await _writeServers(servers);
  }

  /// Remove a server by URL.
  Future<void> removeServer(String url) async {
    final servers = await loadServers();
    servers.removeWhere((s) => s.url == url);
    await _writeServers(servers);
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  static void _check(http.Response response, String what) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw StateError('Google Drive $what: HTTP ${response.statusCode}');
  }

  /// Find the file ID of servers.json in appDataFolder.
  Future<String?> _findFileId(Map<String, String> headers) async {
    final query = Uri.encodeQueryComponent(
        "name = '$_fileName' and 'appDataFolder' in parents and trashed = false");
    final uri = Uri.parse(
        '$_driveApiBase/files?spaces=appDataFolder&q=$query&fields=files(id)');

    final response = await http.get(uri, headers: headers).timeout(_timeout);
    _check(response, 'list');

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final files = data['files'] as List<dynamic>? ?? [];
    if (files.isEmpty) return null;

    return (files.first as Map<String, dynamic>)['id'] as String?;
  }

  /// Download file content by ID.
  Future<String> _downloadFile(
      String fileId, Map<String, String> headers) async {
    final uri =
        Uri.parse('$_driveApiBase/files/$fileId?alt=media');
    final response = await http.get(uri, headers: headers).timeout(_timeout);
    _check(response, 'download');
    return utf8.decode(response.bodyBytes);
  }

  /// Write the full server list to Drive (create or update).
  Future<void> _writeServers(List<ServerConnection> servers) async {
    final headers = await _headers();

    final jsonContent =
        jsonEncode({'servers': servers.map((s) => s.toJson()).toList()});

    final fileId = await _findFileId(headers);

    if (fileId != null) {
      // Update existing file
      await _updateFile(fileId, jsonContent, headers);
    } else {
      // Create new file in appDataFolder
      await _createFile(jsonContent, headers);
    }
  }

  /// Create a new file in appDataFolder.
  Future<void> _createFile(
      String content, Map<String, String> headers) async {
    // Multipart upload: metadata + content
    final metadata = jsonEncode({
      'name': _fileName,
      'parents': ['appDataFolder'],
    });

    const boundary = '---drive_boundary---';
    final body = '--$boundary\r\n'
        'Content-Type: application/json; charset=UTF-8\r\n\r\n'
        '$metadata\r\n'
        '--$boundary\r\n'
        'Content-Type: application/json\r\n\r\n'
        '$content\r\n'
        '--$boundary--';

    final uri = Uri.parse(
        '$_driveUploadBase/files?uploadType=multipart');

    final createResp = await http.post(
      uri,
      headers: {
        ...headers,
        'Content-Type': 'multipart/related; boundary=$boundary',
      },
      body: body,
    ).timeout(_timeout);
    _check(createResp, 'create');
  }

  /// Update an existing file's content.
  Future<void> _updateFile(
      String fileId, String content, Map<String, String> headers) async {
    final uri = Uri.parse(
        '$_driveUploadBase/files/$fileId?uploadType=media');

    final updateResp = await http.patch(
      uri,
      headers: {
        ...headers,
        'Content-Type': 'application/json',
      },
      body: content,
    ).timeout(_timeout);
    _check(updateResp, 'update');
  }
}
