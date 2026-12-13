import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.profile});
  final AppUser profile;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _busy = false;

  Future<void> _seed() async {
    setState(() => _busy = true);
    try {
      await DbService.seed();
      _toast('Жишиг өгөгдөл амжилттай орлоо.');
    } catch (e) {
      _toast('Алдаа гарлаа: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Профайл'),
        actions: [
          TextButton(onPressed: AuthService.logout, child: const Text('Гарах')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: kPrimary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Text(
                    p.name.isEmpty ? '?' : p.name.characters.first.toUpperCase(),
                    style: const TextStyle(fontSize: 24, color: kPrimary),
                  ),
                ),
                const SizedBox(height: 8),
                Text(p.name,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Text(roleLabels[p.role] ?? p.role,
                    style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: const Text('Имэйл'),
                  subtitle: Text(AuthService.currentUser?.email ?? '—'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Утас'),
                  subtitle: Text(p.phone.isEmpty ? '—' : p.phone),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: const Text('Аймаг / хот'),
                  subtitle: Text(p.aimag.isEmpty ? '—' : p.aimag),
                ),
              ],
            ),
          ),
          if (p.isVet) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _busy ? null : _seed,
              icon: const Icon(Icons.cloud_upload_outlined),
              label: const Text('Жишиг өгөгдөл оруулах (хуваарь, гарын авлага)'),
            ),
          ],
          const SizedBox(height: 16),
          Text(vetDisclaimer, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
        ],
      ),
    );
  }
}
