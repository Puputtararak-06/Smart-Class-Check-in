import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/checkin_screen.dart';
import 'screens/finish_screen.dart';
import 'screens/student_info_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Check-in',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF185FA5),
          primary: const Color(0xFF185FA5),
          secondary: const Color(0xFF3C34B9),
        ),
        useMaterial3: true,
      ),
      initialRoute: '/splash',           // ✅ ใช้ initialRoute แทน home:
      routes: {
        '/splash':  (context) => const AppEntry(),
        '/':        (context) => const HomeScreen(),
        '/checkin': (context) => const CheckinScreen(),
        '/finish':  (context) => const FinishScreen(),
        '/setup':   (context) => const StudentInfoScreen(),
      },
    );
  }
}

// ── Splash + เช็ค student_id ──────────────────
class AppEntry extends StatefulWidget {
  const AppEntry({super.key});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  @override
  void initState() {
    super.initState();
    _checkStudent();
  }

  Future<void> _checkStudent() async {
    await Future.delayed(const Duration(milliseconds: 800));
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('student_id');
    if (mounted) {
      if (id == null || id.isEmpty) {
        Navigator.pushReplacementNamed(context, '/setup');
      } else {
        Navigator.pushReplacementNamed(context, '/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFDBEAFE),
              Color(0xFFE0E7FF),
              Color(0xFFEDE9FE),
            ],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.school_rounded,
                size: 64,
                color: Color(0xFF185FA5),
              ),
              SizedBox(height: 16),
              Text(
                'Smart Check-in',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0C447C),
                ),
              ),
              SizedBox(height: 24),
              CircularProgressIndicator(
                color: Color(0xFF185FA5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
