import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/orbit_provider.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<OrbitProvider>();
    const cyan = Color(0xFF00D4FF);
    return Scaffold(
      backgroundColor: const Color(0xFF020A14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: cyan),
        title: const Text('Reminders', style: TextStyle(color: cyan)),
      ),
      body: p.reminders.isEmpty
          ? const Center(
              child: Text('কোনো reminder নেই।\nবলুন: "remind me to ..."',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 16)))
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: p.reminders.length,
              itemBuilder: (_, i) {
                final r = p.reminders[i];
                return Card(
                  color: const Color(0xFF0A1E30),
                  child: ListTile(
                    leading: Checkbox(
                      value: r.done,
                      activeColor: cyan,
                      onChanged: (_) => p.toggleReminder(r),
                    ),
                    title: Text(r.text,
                        style: TextStyle(
                          color: Colors.white,
                          decoration:
                              r.done ? TextDecoration.lineThrough : null,
                        )),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.white38),
                      onPressed: () => p.deleteReminder(r),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
