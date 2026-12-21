import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'providers/orbit_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => OrbitProvider()..init(),
      child: const OrbitApp(),
    ),
  );
}

class OrbitApp extends StatelessWidget {
  const OrbitApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ORBIT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF020A14),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00D4FF),
          surface: Color(0xFF0A1E30),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
