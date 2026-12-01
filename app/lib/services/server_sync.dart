import 'apple_auth_service.dart';
import 'auth_service.dart';
import 'drive_service.dart';

/// Where the list of AGB servers you connected to is kept: Google Drive when
/// signed in with Google, the Lifecharger accounts server when signed in with
/// Apple, nowhere (this device only) without an account.
class ServerSync {
  ServerSync._();

  static bool get available => AuthService.instance.isSignedIn || AppleAuthService.instance.isSignedIn;

  static Future<List<ServerConnection>> loadServers() async {
    if (AuthService.instance.isSignedIn) return DriveService.instance.loadServers();
    if (AppleAuthService.instance.isSignedIn) return AppleAuthService.instance.loadServers();
    return const [];
  }

  static Future<void> saveServer(ServerConnection server) async {
    if (AuthService.instance.isSignedIn) await DriveService.instance.saveServer(server);
    if (AppleAuthService.instance.isSignedIn) await AppleAuthService.instance.saveServer(server);
  }
}
