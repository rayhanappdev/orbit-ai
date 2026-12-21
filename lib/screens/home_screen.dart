import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/orbit_provider.dart';
import '../widgets/orbit_core.dart';
import 'reminders_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  late Timer _clock;
  DateTime _now = DateTime.now();

  static const _chips = [
    'কয়টা বাজে', 'আবহাওয়া', 'Open YouTube', '25*4',
    'Flashlight', 'Battery', 'খবর', 'Alarm 7:30', 'Timer 5', 'Joke', 'Help',
  ];

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(OrbitProvider p, String text) {
    if (text.trim().isEmpty) return;
    _input.clear();
    p.handle(text);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  String get _clockText {
    final h = _now.hour % 12 == 0 ? 12 : _now.hour % 12;
    final m = _now.minute.toString().padLeft(2, '0');
    final s = _now.second.toString().padLeft(2, '0');
    return '$h:$m:$s ${_now.hour < 12 ? 'AM' : 'PM'}';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OrbitProvider>();
    _scrollToEnd();
    const cyan = Color(0xFF00D4FF);
    return Scaffold(
      backgroundColor: const Color(0xFF020A14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('O R B I T',
            style: TextStyle(
                color: cyan, letterSpacing: 6, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.alarm, color: cyan),
            tooltip: 'Reminders',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const RemindersScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: cyan),
            tooltip: 'Settings',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.4),
            radius: 1.2,
            colors: [Color(0xFF06283D), Color(0xFF020A14)],
          ),
        ),
        child: Column(
          children: [
            Text(_clockText,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 15, letterSpacing: 2)),
            const SizedBox(height: 4),
            OrbitCore(state: p.state, onTap: p.listenAndRun),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _chips.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ActionChip(
                  label: Text(_chips[i],
                      style: const TextStyle(color: cyan, fontSize: 13)),
                  backgroundColor: const Color(0xFF06283D),
                  side: const BorderSide(color: Color(0xFF0E4A66)),
                  onPressed: () => _send(p, _chips[i]),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(14),
                itemCount: p.messages.length,
                itemBuilder: (_, i) {
                  final m = p.messages[i];
                  return Align(
                    alignment:
                        m.fromUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.82),
                      decoration: BoxDecoration(
                        color: m.fromUser
                            ? const Color(0xFF0B4F6C)
                            : const Color(0xFF0A1E30),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: m.fromUser
                                ? cyan.withValues(alpha: 0.5)
                                : const Color(0xFF123A52)),
                      ),
                      child: Text(m.text,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 15, height: 1.35)),
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _input,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'ORBIT-কে বলুন বা লিখুন...',
                          hintStyle: const TextStyle(color: Colors.white38),
                          filled: true,
                          fillColor: const Color(0xFF0A1E30),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28),
                            borderSide:
                                const BorderSide(color: Color(0xFF123A52)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28),
                            borderSide:
                                const BorderSide(color: Color(0xFF123A52)),
                          ),
                        ),
                        onSubmitted: (v) => _send(p, v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: cyan,
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Color(0xFF020A14)),
                        onPressed: () => _send(p, _input.text),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
