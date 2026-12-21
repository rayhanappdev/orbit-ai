import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/message.dart';
import '../services/brain.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import '../services/weather_service.dart';

enum OrbitState { idle, listening, thinking, speaking }

class OrbitProvider extends ChangeNotifier {
  final _brain = OrbitBrain();
  final _voice = VoiceService();
  final _weather = WeatherService();
  final _storage = StorageService();
  final _random = Random();

  final List<ChatMessage> messages = [];
  final List<Reminder> reminders = [];
  OrbitState state = OrbitState.idle;
  bool voiceReplies = true;
  bool banglaVoiceInput = false;
  bool speechAvailable = false;

  Future<void> init() async {
    messages.addAll(await _storage.loadMessages());
    reminders.addAll(await _storage.loadReminders());
    speechAvailable = await _voice.isSpeechAvailable();
    if (messages.isEmpty) {
      messages.add(ChatMessage(_brain.greeting(DateTime.now()), fromUser: false));
    }
    notifyListeners();
  }

  void setVoiceReplies(bool v) { voiceReplies = v; notifyListeners(); }
  void setBanglaVoiceInput(bool v) { banglaVoiceInput = v; notifyListeners(); }

  Future<void> listenAndRun() async {
    state = OrbitState.listening;
    notifyListeners();
    final text = await _voice.listen(locale: banglaVoiceInput ? 'bn_BD' : 'en_US');
    state = OrbitState.idle;
    notifyListeners();
    if (text == null || text.trim().isEmpty) {
      _reply('শুনতে পাইনি। মাইক permission দিয়ে আবার বলুন, অথবা লিখুন।', speak: false);
      return;
    }
    await handle(text);
  }

  Future<void> handle(String raw) async {
    final text = raw.trim();
    if (text.isEmpty) return;
    messages.add(ChatMessage(text, fromUser: true));
    state = OrbitState.thinking;
    notifyListeners();

    final cmd = _brain.parse(text);
    final now = DateTime.now();
    String answer;
    switch (cmd.intent) {
      case Intent.greeting:
        answer = _brain.greeting(now);
        break;
      case Intent.time:
        answer = _brain.timeText(now);
        break;
      case Intent.date:
        answer = _brain.dateText(now);
        break;
      case Intent.weather:
        answer = await _weather.dhakaWeather();
        break;
      case Intent.openSite:
        final ok = await _voice.openUrl(cmd.argument);
        answer = ok ? 'খুলছি: ${cmd.argument}' : 'দুঃখিত, খুলতে পারলাম না।';
        break;
      case Intent.search:
        final q = Uri.encodeQueryComponent(cmd.argument);
        final ok = await _voice.openUrl('https://www.google.com/search?q=$q');
        answer = ok ? '"${cmd.argument}" Google-এ খুঁজছি।' : 'Search খুলতে পারলাম না।';
        break;
      case Intent.reminderAdd:
        if (cmd.argument.isEmpty) {
          answer = 'কী মনে করিয়ে দেব? বলুন: "remind me to ..."';
        } else {
          reminders.add(Reminder(cmd.argument));
          await _storage.saveReminders(reminders);
          answer = 'ঠিক আছে, মনে রাখলাম: ${cmd.argument}';
        }
        break;
      case Intent.reminderList:
        final open = reminders.where((r) => !r.done).toList();
        answer = open.isEmpty
            ? 'কোনো reminder নেই।'
            : 'আপনার reminder:\n${open.asMap().entries.map((e) => '${e.key + 1}. ${e.value.text}').join('\n')}';
        break;
      case Intent.calculate:
        final v = _brain.evaluate(cmd.argument);
        answer = v == null
            ? 'হিসাবটা বুঝতে পারিনি। যেমন: 25*4'
            : '${cmd.argument} = ${_brain.formatNumber(v)}';
        break;
      case Intent.joke:
        answer = OrbitBrain.jokes[_random.nextInt(OrbitBrain.jokes.length)];
        break;
      case Intent.identity:
        answer = 'আমি ORBIT — আপনার personal AI assistant. Md Rabbi Rayhan আমাকে বানিয়েছেন।';
        break;
      case Intent.help:
        answer = OrbitBrain.helpText;
        break;
      case Intent.thanks:
        answer = 'স্বাগতম, Md. সবসময় আছি।';
        break;

      case Intent.flashlight:
        final on = await _voice.toggleFlashlight();
        answer = on ? 'Flashlight on করলাম। আবার বললে off হবে।' : 'Flashlight off করলাম / পাওয়া যায়নি।';
        break;
      case Intent.battery:
        final level = await _voice.batteryLevel();
        answer = level == null ? 'Battery তথ্য পাওয়া যায়নি।' : 'Battery এখন $level% আছে।';
        break;
      case Intent.news:
        final ok = await _voice.openUrl('https://news.google.com/?hl=bn&gl=BD');
        answer = ok ? 'আজকের খবর খুলছি।' : 'News খুলতে পারলাম না।';
        break;
      case Intent.translate:
        if (cmd.argument.isEmpty) {
          answer = 'কী translate করব? বলুন: "translate hello"';
        } else {
          final q = Uri.encodeQueryComponent(cmd.argument);
          final ok = await _voice.openUrl('https://translate.google.com/?sl=auto&tl=bn&text=$q');
          answer = ok ? '"${cmd.argument}" translate খুলছি।' : 'Translate খুলতে পারলাম না।';
        }
        break;
      case Intent.alarm:
        if (cmd.argument.isEmpty) {
          answer = 'কয়টায় alarm? বলুন: "alarm 7:30"';
        } else {
          final parts = cmd.argument.split(':');
          final ok = await _voice.setAlarm(int.parse(parts[0]), int.parse(parts[1]));
          answer = ok ? 'Alarm set করলাম ${cmd.argument}-এ।' : 'Alarm app খুলতে পারলাম না।';
        }
        break;
      case Intent.timer:
        final mins = int.tryParse(cmd.argument) ?? 5;
        final ok = await _voice.setTimer(mins);
        answer = ok ? '$mins minute timer set করলাম।' : 'Timer খুলতে পারলাম না।';
        break;
      case Intent.call:
        if (cmd.argument.isEmpty) {
          answer = 'কোন নম্বরে call করব? নম্বরটা বলুন।';
        } else {
          final ok = await _voice.openUrl('tel:${cmd.argument}');
          answer = ok ? '${cmd.argument} নম্বরে call করছি।' : 'Call করা গেল না।';
        }
        break;
      case Intent.sms:
        if (cmd.argument.isEmpty) {
          answer = 'কোন নম্বরে SMS পাঠাব? নম্বরটা বলুন।';
        } else {
          final ok = await _voice.openUrl('sms:${cmd.argument}');
          answer = ok ? '${cmd.argument} নম্বরে SMS খুলছি।' : 'SMS খোলা গেল না।';
        }
        break;
      case Intent.unknown:
        answer = 'বুঝতে পারিনি। "help" বললে আমি কী কী পারি জানতে পারবেন।';
        break;
    }
    _reply(answer);
  }

  void _reply(String text, {bool speak = true}) {
    messages.add(ChatMessage(text, fromUser: false));
    _storage.saveMessages(messages.length > 100
        ? messages.sublist(messages.length - 100)
        : messages);
    if (speak && voiceReplies) {
      state = OrbitState.speaking;
      notifyListeners();
      _voice.speak(text).then((_) {
        state = OrbitState.idle;
        notifyListeners();
      });
    } else {
      state = OrbitState.idle;
      notifyListeners();
    }
  }

  void toggleReminder(Reminder r) {
    r.done = !r.done;
    _storage.saveReminders(reminders);
    notifyListeners();
  }

  void deleteReminder(Reminder r) {
    reminders.remove(r);
    _storage.saveReminders(reminders);
    notifyListeners();
  }

  void clearChat() {
    messages.clear();
    messages.add(ChatMessage(_brain.greeting(DateTime.now()), fromUser: false));
    _storage.saveMessages(messages);
    notifyListeners();
  }
}
