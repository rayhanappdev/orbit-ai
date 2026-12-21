import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/orbit_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<OrbitProvider>();
    const cyan = Color(0xFF00D4FF);
    return Scaffold(
      backgroundColor: const Color(0xFF020A14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: cyan),
        title: const Text('Settings', style: TextStyle(color: cyan)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          SwitchListTile(
            title: const Text('Voice replies (কথা বলে উত্তর)',
                style: TextStyle(color: Colors.white)),
            value: p.voiceReplies,
            activeThumbColor: cyan,
            onChanged: p.setVoiceReplies,
          ),
          SwitchListTile(
            title: const Text('Bangla voice input (বাংলায় বলুন)',
                style: TextStyle(color: Colors.white)),
            subtitle: const Text('Off থাকলে English voice input',
                style: TextStyle(color: Colors.white38)),
            value: p.banglaVoiceInput,
            activeThumbColor: cyan,
            onChanged: p.setBanglaVoiceInput,
          ),
          ListTile(
            leading: Icon(
                p.speechAvailable ? Icons.mic : Icons.mic_off, color: cyan),
            title: Text(
                p.speechAvailable
                    ? 'Voice input available on this phone'
                    : 'Voice input not available — text input ব্যবহার করুন',
                style: const TextStyle(color: Colors.white70)),
          ),
          const Divider(color: Color(0xFF123A52)),
          ListTile(
            leading: const Icon(Icons.delete_sweep, color: Colors.redAccent),
            title: const Text('Clear chat history',
                style: TextStyle(color: Colors.redAccent)),
            onTap: () {
              p.clearChat();
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Chat cleared')));
            },
          ),
          const SizedBox(height: 24),
          const Text('ORBIT v1.0.0\nBuilt by Md Rabbi Rayhan',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }
}
