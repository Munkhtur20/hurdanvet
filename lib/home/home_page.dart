import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/db_service.dart';

/// Таван хошуу малын вакцинжуулалт, хугацаат эмчилгээний сарын хуваарь.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.profile});
  final AppUser profile;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _month = DateTime.now().month;
  late final Stream<List<ScheduleItem>> _stream = DbService.schedules();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text('Сайн байна уу, ${widget.profile.name}'),
        ),
        body: Column(
          children: [
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: 12,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ChoiceChip(
                  label: Text('${i + 1}-р сар'),
                  selected: _month == i + 1,
                  onSelected: (_) => setState(() => _month = i + 1),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Text(
                scheduleDisclaimer,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<ScheduleItem>>(
                stream: _stream,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Center(child: Text('Алдаа: ${snap.error}'));
                  }
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final all = snap.data!;
                  if (all.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Хуваарь хоосон байна. Малын эмч (админ) Профайл хэсгээс жишиг өгөгдлийг оруулна.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  final thisMonth =
                      all.where((s) => s.months.contains(_month)).toList();
                  final regional = all.where((s) => s.months.isEmpty).toList();
                  return ListView(
                    padding: const EdgeInsets.only(bottom: 16),
                    children: [
                      const _SectionTitle('Энэ сарын ажил'),
                      if (thisMonth.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: Text('Энэ сард товлосон ажил алга.'),
                        ),
                      for (final s in thisMonth) _ScheduleCard(item: s),
                      if (regional.isNotEmpty) ...[
                        const _SectionTitle('Бүс нутгаар тодорхойлогдох вакцин'),
                        for (final s in regional) _ScheduleCard(item: s),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
      );
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.item});
  final ScheduleItem item;

  @override
  Widget build(BuildContext context) {
    final vaccine = item.kind == 'vaccine';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              vaccine ? Icons.vaccines_outlined : Icons.healing_outlined,
              color: vaccine ? Colors.indigo : kPrimary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(
                    '${vaccine ? 'Вакцинжуулалт' : 'Хугацаат эмчилгээ'} · '
                    '${item.animalTypes.map(typeLabel).join(', ')}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  if (item.note.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(item.note, style: const TextStyle(fontSize: 13)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
