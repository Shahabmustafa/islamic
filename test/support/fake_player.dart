import 'dart:async';

import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';

/// Records what the app asks the phone's player to load.
class FakePlayerPlatform extends JustAudioPlatform {
  final players = <FakePlayer>[];
  final loads = <List<String>>[];

  /// Queue positions the app asked for, by seeking or as the first item.
  final starts = <int?>[];

  @override
  Future<AudioPlayerPlatform> init(InitRequest request) async {
    final p = FakePlayer(request.id, loads, starts);
    players.add(p);
    return p;
  }

  @override
  Future<DisposePlayerResponse> disposePlayer(DisposePlayerRequest r) async =>
      DisposePlayerResponse();
}

class FakePlayer extends AudioPlayerPlatform {
  FakePlayer(super.id, this.loads, this.starts);
  final List<List<String>> loads;
  final List<int?> starts;
  final _events = StreamController<PlaybackEventMessage>.broadcast();

  @override
  Stream<PlaybackEventMessage> get playbackEventMessageStream => _events.stream;

  void emit(ProcessingStateMessage state, int index, {int? error}) =>
      _events.add(
        PlaybackEventMessage(
          processingState: state,
          updateTime: DateTime.now(),
          updatePosition: Duration.zero,
          bufferedPosition: Duration.zero,
          duration: const Duration(seconds: 5),
          icyMetadata: null,
          currentIndex: index,
          androidAudioSessionId: null,
          errorCode: error,
          errorMessage: error == null ? null : 'Source error',
        ),
      );

  @override
  Future<LoadResponse> load(LoadRequest request) async {
    final list = request.audioSourceMessage as ConcatenatingAudioSourceMessage;
    loads.add([
      for (final c in list.children) (c as UriAudioSourceMessage).uri,
    ]);
    starts.add(request.initialIndex);
    emit(ProcessingStateMessage.ready, request.initialIndex ?? 0);
    return LoadResponse(duration: const Duration(seconds: 5));
  }

  @override
  Future<PlayResponse> play(PlayRequest request) async => PlayResponse();
  @override
  Future<PauseResponse> pause(PauseRequest request) async => PauseResponse();
  @override
  Future<SetVolumeResponse> setVolume(SetVolumeRequest r) async =>
      SetVolumeResponse();
  @override
  Future<SetSpeedResponse> setSpeed(SetSpeedRequest r) async =>
      SetSpeedResponse();
  @override
  Future<SetPitchResponse> setPitch(SetPitchRequest r) async =>
      SetPitchResponse();
  @override
  Future<SetSkipSilenceResponse> setSkipSilence(
    SetSkipSilenceRequest r,
  ) async => SetSkipSilenceResponse();
  @override
  Future<SetLoopModeResponse> setLoopMode(SetLoopModeRequest r) async =>
      SetLoopModeResponse();
  @override
  Future<SetShuffleModeResponse> setShuffleMode(
    SetShuffleModeRequest r,
  ) async => SetShuffleModeResponse();
  @override
  Future<SetShuffleOrderResponse> setShuffleOrder(
    SetShuffleOrderRequest r,
  ) async => SetShuffleOrderResponse();
  @override
  Future<SeekResponse> seek(SeekRequest r) async {
    starts.add(r.index);
    emit(ProcessingStateMessage.ready, r.index ?? 0);
    return SeekResponse();
  }

  @override
  Future<SetAndroidAudioAttributesResponse> setAndroidAudioAttributes(
    SetAndroidAudioAttributesRequest r,
  ) async => SetAndroidAudioAttributesResponse();
}
