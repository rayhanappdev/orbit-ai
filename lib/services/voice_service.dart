import 'package:flutter/services.dart';

/// Native Android voice: TextToSpeech + SpeechRecognizer via platform channel.
class VoiceService {
  static const _channel = MethodChannel('orbit_ai/voice');

  Future<bool> speak(String text) async {
    try {
      return await _channel.invokeMethod<bool>('speak', {'text': text}) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> stopSpeaking() async {
    try { await _channel.invokeMethod('stopSpeaking'); } catch (_) {}
  }

  /// Returns recognised text, or null if unavailable/cancelled.
  Future<String?> listen({String locale = 'en_US'}) async {
    try {
      return await _channel.invokeMethod<String>('listen', {'locale': locale});
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<bool> toggleFlashlight() async {
    try {
      return await _channel.invokeMethod<bool>('toggleFlashlight') ?? false;
    } catch (_) { return false; }
  }

  Future<int?> batteryLevel() async {
    try {
      return await _channel.invokeMethod<int>('batteryLevel');
    } catch (_) { return null; }
  }

  Future<bool> setAlarm(int hour, int minute) async {
    try {
      return await _channel.invokeMethod<bool>('setAlarm', {'hour': hour, 'minute': minute}) ?? false;
    } catch (_) { return false; }
  }

  Future<bool> setTimer(int minutes) async {
    try {
      return await _channel.invokeMethod<bool>('setTimer', {'minutes': minutes}) ?? false;
    } catch (_) { return false; }
  }

  Future<bool> openUrl(String url) async {
    try {
      return await _channel.invokeMethod<bool>('openUrl', {'url': url}) ?? false;
    } catch (_) { return false; }
  }

  Future<bool> isSpeechAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('isSpeechAvailable') ?? false;
    } catch (_) {
      return false;
    }
  }
}
