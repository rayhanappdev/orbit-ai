class ChatMessage {
  final String text;
  final bool fromUser;
  final DateTime time;
  ChatMessage(this.text, {required this.fromUser, DateTime? time})
      : time = time ?? DateTime.now();
  Map<String, dynamic> toJson() => {
        'text': text,
        'fromUser': fromUser,
        'time': time.toIso8601String(),
      };
  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        j['text'] as String,
        fromUser: j['fromUser'] as bool,
        time: DateTime.tryParse(j['time'] as String? ?? ''),
      );
}

class Reminder {
  final String text;
  final DateTime created;
  bool done;
  Reminder(this.text, {DateTime? created, this.done = false})
      : created = created ?? DateTime.now();
  Map<String, dynamic> toJson() =>
      {'text': text, 'created': created.toIso8601String(), 'done': done};
  factory Reminder.fromJson(Map<String, dynamic> j) => Reminder(
        j['text'] as String,
        created: DateTime.tryParse(j['created'] as String? ?? ''),
        done: j['done'] as bool? ?? false,
      );
}
