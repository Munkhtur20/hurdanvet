import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/db_service.dart';

const _guideIcons = <IconData>[
  Icons.directions_run,
  Icons.spa_outlined,
  Icons.accessibility_new,
  Icons.air,
  Icons.grass,
  Icons.local_hospital_outlined,
];

/// Хурдан морины эмчилгээ, арчилгааны 6 чиглэлийн гарын авлага.
class RacehorsePage extends StatefulWidget {
  const RacehorsePage({super.key, required this.profile});
  final AppUser profile;

  @override
  State<RacehorsePage> createState() => _RacehorsePageState();
}

class _RacehorsePageState extends State<RacehorsePage> {
  late final Stream<List<Guide>> _stream = DbService.guides();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Хурдан морь')),
        body: StreamBuilder<List<Guide>>(
          stream: _stream,
          builder: (context, snap) {
            if (snap.hasError) return Center(child: Text('Алдаа: ${snap.error}'));
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final guides = snap.data!;
            if (guides.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Гарын авлага хоосон байна. Малын эмч (админ) Профайл хэсгээс жишиг өгөгдлийг оруулна.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(vetDisclaimer,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                ),
                for (var i = 0; i < guides.length; i++)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFE1EEE8),
                        child: Icon(_guideIcons[i % _guideIcons.length], color: kPrimary),
                      ),
                      title: Text(guides[i].title),
                      subtitle: Text(guides[i].summary),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GuideDetailPage(guide: guides[i]),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
}

class GuideDetailPage extends StatelessWidget {
  const GuideDetailPage({super.key, required this.guide});
  final Guide guide;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(guide.title)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(guide.summary,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(guide.content, style: const TextStyle(fontSize: 16, height: 1.5)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.orange),
                  SizedBox(width: 8),
                  Expanded(child: Text(vetDisclaimer)),
                ],
              ),
            ),
          ],
        ),
      );
}
