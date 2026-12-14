import 'dart:async';

import 'package:audio_service/audio_service.dart' as aas;
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../core/models.dart';
import 'recitation_handler.dart';

/// مشغل التلاوة (بث من خادم القارئ المختار) مع تحكّم كامل وإشعار وسائط.
class AudioService extends ChangeNotifier {
  static RecitationHandler? _handler;

  static Future<void> initHandler() async {
    _handler ??= await aas.AudioService.init(
      builder: RecitationHandler.new,
      config: const aas.AudioServiceConfig(
        androidNotificationChannelId: 'com.maghfira.app.recitation',
        androidNotificationChannelName: 'التلاوة',
        androidNotificationChannelDescription: 'تشغيل تلاوة القرآن في الخلفية',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      ),
    );
  }

  Reciter? _reciter;
  int? _surah;
  bool _loading = false;
  String? _error;
  StreamSubscription<PlayerState>? _stateSub;

  AudioService() {
    final h = _handler;
    if (h != null) {
      _stateSub = h.player.playerStateStream.listen((_) => notifyListeners());
    }
  }

  AudioPlayer? get _player => _handler?.player;

  bool get isPlaying => _player?.playing ?? false;
  bool get isLoading => _loading;
  String? get error => _error;
  int? get surah => _surah;
  Reciter? get reciter => _reciter;

  Duration get position => _player?.position ?? Duration.zero;
  Duration? get duration => _player?.duration;

  Stream<Duration> get positionStream =>
      _player?.positionStream ?? const Stream<Duration>.empty();
  Stream<Duration?> get durationStream =>
      _player?.durationStream ?? const Stream<Duration?>.empty();
  Stream<bool> get playingStream =>
      _player?.playingStream ?? const Stream<bool>.empty();

  Future<void> seek(Duration to) async {
    await _player?.seek(to);
    notifyListeners();
  }

  Future<void> toggle(Reciter reciter, int surahNumber,
      {String? surahName}) async {
    _error = null;
    final h = _handler;
    if (h == null) {
      _error = 'المشغّل مش جاهز';
      notifyListeners();
      return;
    }
    if (_surah == surahNumber && _reciter?.id == reciter.id) {
      if (h.player.playing) {
        await h.pause();
      } else {
        await h.play();
      }
      notifyListeners();
      return;
    }
    _loading = true;
    _reciter = reciter;
    _surah = surahNumber;
    notifyListeners();
    try {
      await h.playUrl(
        reciter.surahUrl(surahNumber),
        title: surahName ?? 'سورة $surahNumber',
        artist: reciter.name,
      );
    } catch (e) {
      _error = 'تعذّر تشغيل التلاوة';
      _surah = null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> stop() async {
    await _handler?.stop();
    _surah = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    super.dispose();
  }
}
