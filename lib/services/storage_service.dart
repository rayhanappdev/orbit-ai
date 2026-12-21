import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import '../models/message.dart';

class StorageService {
  static const _channel = MethodChannel('orbit_ai/voice');
  Future<File> _file(String name) async {
    final dir = await _channel.invokeMethod<String>('filesDir');
    return File('$dir/$name');
  }

  Future<void> saveMessages(List<ChatMessage> msgs) async {
    try {
      final f = await _file('orbit_messages.json');
      await f.writeAsString(jsonEncode(msgs.map((m) => m.toJson()).toList()));
    } catch (_) {}
  }

  Future<List<ChatMessage>> loadMessages() async {
    try {
      final f = await _file('orbit_messages.json');
      if (!await f.exists()) return [];
      final list = jsonDecode(await f.readAsString()) as List;
      return list.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveReminders(List<Reminder> items) async {
    try {
      final f = await _file('orbit_reminders.json');
      await f.writeAsString(jsonEncode(items.map((r) => r.toJson()).toList()));
    } catch (_) {}
  }

  Future<List<Reminder>> loadReminders() async {
    try {
      final f = await _file('orbit_reminders.json');
      if (!await f.exists()) return [];
      final list = jsonDecode(await f.readAsString()) as List;
      return list.map((e) => Reminder.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }
}
