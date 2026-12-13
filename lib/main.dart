import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'auth/auth_page.dart';
import 'core/theme.dart';
import 'firebase_options.dart';
import 'models/models.dart';
import 'services/auth_service.dart';
import 'services/db_service.dart';
import 'shell/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const HurdanVetApp());
}

class HurdanVetApp extends StatelessWidget {
  const HurdanVetApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'HurdanVet',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const _Root(),
      );
}

/// Нэвтэрсэн эсэх болон профайлын дүрийг (herder / vet) шалгаж дэлгэц сонгоно.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const _Message(text: 'Ачаалж байна…');
          }
          final user = snap.data;
          if (user == null) return const AuthPage();
          return StreamBuilder<AppUser?>(
            stream: DbService.userStream(user.uid),
            builder: (context, ps) {
              if (ps.hasError) {
                return _Message(
                  text: 'Профайл уншихад алдаа гарлаа: ${ps.error}',
                  showLogout: true,
                );
              }
              final profile = ps.data;
              if (profile == null) {
                return const _Message(text: 'Профайл үүсгэж байна…', showLogout: true);
              }
              return AppShell(profile: profile);
            },
          );
        },
      );
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.showLogout = false});
  final String text;
  final bool showLogout;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!showLogout) const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(text, textAlign: TextAlign.center),
                if (showLogout) ...[
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: AuthService.logout,
                    child: const Text('Гарах'),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
}
