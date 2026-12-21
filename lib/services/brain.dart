/// ORBIT command brain: pure Dart, English + Bangla (script & romanised).
enum Intent {
  greeting, time, date, weather, openSite, search, reminderAdd,
  reminderList, calculate, joke, identity, help, thanks, unknown,
  call, sms, alarm, timer, flashlight, battery, translate, news
}

class ParsedCommand {
  final Intent intent;
  final String argument;
  const ParsedCommand(this.intent, [this.argument = '']);
}

class OrbitBrain {
  static const sites = <String, String>{
    'youtube': 'https://www.youtube.com',
    'ইউটিউব': 'https://www.youtube.com',
    'facebook': 'https://www.facebook.com',
    'ফেসবুক': 'https://www.facebook.com',
    'google': 'https://www.google.com',
    'গুগল': 'https://www.google.com',
    'whatsapp': 'https://wa.me',
    'হোয়াটসঅ্যাপ': 'https://wa.me',
    'maps': 'https://maps.google.com',
    'ম্যাপ': 'https://maps.google.com',
    'shekhai': 'https://shekhai.com',
    'শেখাই': 'https://shekhai.com',
    'gmail': 'https://mail.google.com',
    'github': 'https://github.com/rayhanappdev',
    'instagram': 'https://www.instagram.com',
    'ইনস্টাগ্রাম': 'https://www.instagram.com',
  };

  static const jokes = [
    'Why did the computer go to the doctor? It had a virus!',
    'কম্পিউটার কেন হাসে? কারণ তার মাউস আছে!',
    'Why do programmers prefer dark mode? Because light attracts bugs.',
    'Wi-Fi কেন এত জনপ্রিয়? সবাই তার সাথে কানেক্ট হতে চায়!',
    'What did the phone say to the charger? You complete me.',
  ];

  ParsedCommand parse(String raw) {
    final t = raw.trim().toLowerCase();
    if (t.isEmpty) return const ParsedCommand(Intent.unknown);
    bool has(List<String> ks) => ks.any(t.contains);

    if (has(['remind me', 'reminder add', 'মনে করিয়ে দাও', 'mone koriye', 'note koro', 'নোট করো'])) {
      var arg = raw;
      for (final k in ['remind me to', 'remind me', 'reminder add', 'মনে করিয়ে দাও', 'mone koriye dao', 'note koro', 'নোট করো']) {
        arg = arg.replaceAll(RegExp(k, caseSensitive: false), '').trim();
      }
      return ParsedCommand(Intent.reminderAdd, arg);
    }
    if (has(['my reminders', 'reminder list', 'রিমাইন্ডার দেখাও', 'reminder dekhao', 'notes'])) {
      return const ParsedCommand(Intent.reminderList);
    }
    if (has(['weather', 'আবহাওয়া', 'abohawa', 'temperature', 'বৃষ্টি'])) {
      return const ParsedCommand(Intent.weather);
    }
    if (has(['what time', 'time now', 'কয়টা বাজে', 'koyta baje', 'সময় কত', 'current time'])) {
      return const ParsedCommand(Intent.time);
    }
    if (has(['what date', 'today date', 'আজকের তারিখ', 'ajker tarikh', 'কোন দিন', 'what day'])) {
      return const ParsedCommand(Intent.date);
    }
    if (has(['search for', 'search', 'খুঁজো', 'khujo', 'google koro'])) {
      var arg = raw;
      for (final k in ['search for', 'search', 'খুঁজো', 'khujo', 'google koro']) {
        arg = arg.replaceAll(RegExp(k, caseSensitive: false), '').trim();
      }
      if (arg.isNotEmpty) return ParsedCommand(Intent.search, arg);
    }
    if (has(['open', 'খোলো', 'kholo', 'chalao', 'চালাও'])) {
      for (final e in sites.entries) {
        if (t.contains(e.key)) return ParsedCommand(Intent.openSite, e.value);
      }
    }
    for (final e in sites.entries) {
      if (t == e.key) return ParsedCommand(Intent.openSite, e.value);
    }
    // calculator: expression like 25*4, 100/5, calculate 12+8
    final expr = t.replaceAll(RegExp(r'calculate|হিসাব|hisab|koto hoy|কত হয়|=|\?'), '').trim();
    if (RegExp(r'^[\d\s\.\+\-\*\/\(\)x×÷]+$').hasMatch(expr) &&
        RegExp(r'[\+\-\*\/x×÷]').hasMatch(expr)) {
      return ParsedCommand(Intent.calculate, expr);
    }

    if (has(['flashlight', 'torch', 'টর্চ', 'flash on', 'flash off'])) {
      return const ParsedCommand(Intent.flashlight);
    }
    if (has(['battery', 'ব্যাটারি', 'charge koto', 'চার্জ কত'])) {
      return const ParsedCommand(Intent.battery);
    }
    if (has(['news', 'খবর', 'khobor', 'সংবাদ'])) {
      return const ParsedCommand(Intent.news);
    }
    if (has(['translate', 'অনুবাদ', 'onubad'])) {
      var arg = raw;
      for (final k in ['translate', 'অনুবাদ করো', 'অনুবাদ', 'onubad koro', 'onubad']) {
        arg = arg.replaceAll(RegExp(k, caseSensitive: false), '').trim();
      }
      return ParsedCommand(Intent.translate, arg);
    }
    if (has(['alarm', 'অ্যালার্ম', 'alarm dao', 'alarm set'])) {
      final m = RegExp(r'(\d{1,2})[:.](\d{2})').firstMatch(t);
      return ParsedCommand(Intent.alarm, m == null ? '' : '${m.group(1)}:${m.group(2)}');
    }
    if (has(['timer', 'টাইমার'])) {
      final m = RegExp(r'(\d+)').firstMatch(t);
      return ParsedCommand(Intent.timer, m?.group(1) ?? '5');
    }
    if (has(['call ', 'কল করো', 'call koro', 'phone koro', 'ফোন করো'])) {
      final m = RegExp(r'([+\d][\d\s\-]{5,})').firstMatch(raw);
      return ParsedCommand(Intent.call, m?.group(1)?.replaceAll(RegExp(r'[\s\-]'), '') ?? '');
    }
    if (has(['sms', 'message pathao', 'মেসেজ পাঠাও', 'text koro'])) {
      final m = RegExp(r'([+\d][\d\s\-]{5,})').firstMatch(raw);
      return ParsedCommand(Intent.sms, m?.group(1)?.replaceAll(RegExp(r'[\s\-]'), '') ?? '');
    }
    if (has(['joke', 'জোকস', 'হাসাও', 'hasao', 'funny'])) {
      return const ParsedCommand(Intent.joke);
    }
    if (has(['who are you', 'তুমি কে', 'tumi ke', 'your name', 'তোমার নাম'])) {
      return const ParsedCommand(Intent.identity);
    }
    if (has(['help', 'সাহায্য', 'ki korte paro', 'কি করতে পারো', 'commands'])) {
      return const ParsedCommand(Intent.help);
    }
    if (has(['thank', 'ধন্যবাদ', 'dhonnobad'])) {
      return const ParsedCommand(Intent.thanks);
    }
    if (has(['hello', 'hi orbit', 'hey', 'হ্যালো', 'assalamu', 'আসসালামু', 'orbit'])) {
      return const ParsedCommand(Intent.greeting);
    }
    return ParsedCommand(Intent.unknown, raw);
  }

  /// Safe arithmetic evaluator (recursive descent, no eval).
  double? evaluate(String expr) {
    final s = expr.replaceAll('x', '*').replaceAll('×', '*').replaceAll('÷', '/').replaceAll(' ', '');
    var i = 0;
    late double? Function() parseExpr;
    late double? Function() parseTerm;
    late double? Function() parseFactor;
    parseExpr = () {
      var v = parseTerm();
      if (v == null) return null;
      while (i < s.length && (s[i] == '+' || s[i] == '-')) {
        final op = s[i++];
        final r = parseTerm();
        if (r == null) return null;
        v = op == '+' ? v! + r : v! - r;
      }
      return v;
    };
    parseTerm = () {
      var v = parseFactor();
      if (v == null) return null;
      while (i < s.length && (s[i] == '*' || s[i] == '/')) {
        final op = s[i++];
        final r = parseFactor();
        if (r == null || (op == '/' && r == 0)) return null;
        v = op == '*' ? v! * r : v! / r;
      }
      return v;
    };
    parseFactor = () {
      if (i >= s.length) return null;
      if (s[i] == '(') {
        i++;
        final v = parseExpr();
        if (i >= s.length || s[i] != ')') return null;
        i++;
        return v;
      }
      if (s[i] == '-') { i++; final v = parseFactor(); return v == null ? null : -v; }
      final start = i;
      while (i < s.length && RegExp(r'[\d\.]').hasMatch(s[i])) { i++; }
      if (start == i) return null;
      return double.tryParse(s.substring(start, i));
    };
    final result = parseExpr();
    if (result == null || i != s.length) return null;
    return result;
  }

  String formatNumber(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

  String greeting(DateTime now) {
    final h = now.hour;
    final part = h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
    return '$part, Md. ORBIT online and ready. বলুন, কী করতে পারি?';
  }

  String timeText(DateTime now) {
    final h12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final ampm = now.hour < 12 ? 'AM' : 'PM';
    final m = now.minute.toString().padLeft(2, '0');
    return 'এখন সময় $h12:$m $ampm.';
  }

  String dateText(DateTime now) {
    const days = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
    const months = ['January','February','March','April','May','June','July','August','September','October','November','December'];
    return 'আজ ${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}.';
  }

  static const helpText =
      'আমি পারি: সময়/তারিখ/ঢাকার আবহাওয়া, YouTube/Facebook/Instagram/WhatsApp/Maps/Shekhai খুলতে, call/SMS (নম্বর বলুন), alarm (alarm 7:30), timer (timer 5 minute), flashlight, battery, news, translate, '
      'Google search করতে, reminder রাখতে ("remind me to..."), হিসাব করতে (যেমন 25*4), আর জোকস শোনাতে। '
      'মাইক বাটনে চেপে বলুন, অথবা লিখুন।';
}
