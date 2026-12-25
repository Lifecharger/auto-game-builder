// A stand-in for the audioplayers platform that counts what a phone would
// do: players made and still alive, players still sounding, and how often a
// player is asked for its position (each ask is a platform call on a phone).
// Like Android's low-latency players, it never reports that a sound ended.
import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:audioplayers_platform_interface/audioplayers_platform_interface.dart';

class FakeAudio extends AudioplayersPlatformInterface {
  /// Puts the fake in place of the audio plugin. Call before the first sound.
  static FakeAudio install() {
    final fake = FakeAudio();
    AudioplayersPlatformInterface.instance = fake;
    GlobalAudioplayersPlatformInterface.instance = _FakeGlobalAudio();
    AudioCache.instance = _FakeCache();
    return fake;
  }

  final Set<String> alive = {};
  final Set<String> sounding = {};
  int made = 0;
  int starts = 0;
  int positionAsks = 0;
  final Map<String, StreamController<AudioEvent>> _events = {};

  @override
  Future<void> create(String playerId) async {
    made++;
    alive.add(playerId);
  }

  @override
  Future<void> dispose(String playerId) async {
    alive.remove(playerId);
    sounding.remove(playerId);
  }

  @override
  Future<void> resume(String playerId) async {
    starts++;
    sounding.add(playerId);
  }

  @override
  Future<void> stop(String playerId) async => sounding.remove(playerId);

  @override
  Future<void> pause(String playerId) async => sounding.remove(playerId);

  @override
  Future<void> release(String playerId) async => sounding.remove(playerId);

  @override
  Future<void> setSourceUrl(String playerId, String url, {bool? isLocal, String? mimeType}) async {
    scheduleMicrotask(() => _events[playerId]?.add(
        const AudioEvent(eventType: AudioEventType.prepared, isPrepared: true)));
  }

  @override
  Future<int?> getCurrentPosition(String playerId) async {
    positionAsks++;
    return 0;
  }

  @override
  Future<int?> getDuration(String playerId) async => 100;

  @override
  Stream<AudioEvent> getEventStream(String playerId) =>
      (_events[playerId] ??= StreamController<AudioEvent>.broadcast()).stream;

  // Volume, release mode, player mode, logs and the rest: nothing to count.
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _FakeGlobalAudio extends GlobalAudioplayersPlatformInterface {
  @override
  Stream<GlobalAudioEvent> getGlobalEventStream() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

/// Asset sounds are copied to a temporary file on a phone; here every asset
/// just has a made-up path.
class _FakeCache extends AudioCache {
  @override
  Future<String> loadPath(String fileName) async => '/sfx/$fileName';
}
