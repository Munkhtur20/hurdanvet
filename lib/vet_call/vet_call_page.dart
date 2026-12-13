import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/constants.dart';
import '../models/models.dart';
import '../services/db_service.dart';
import 'call_detail_page.dart';
import 'create_call_page.dart';

final _fmt = DateFormat('yyyy.MM.dd HH:mm');
String fmtDate(DateTime? d) => d == null ? '—' : _fmt.format(d);

Color statusColor(String s) {
  switch (s) {
    case 'accepted':
      return Colors.blue;
    case 'onTheWay':
      return Colors.orange;
    case 'done':
      return Colors.green;
    default:
      return Colors.grey;
  }
}

/// Уяач/малчинд: өөрийн дуудлагууд + шинэ дуудлага өгөх.
/// Малын эмчид: ирсэн дуудлагуудыг харах, хүлээн авах.
class VetCallPage extends StatefulWidget {
  const VetCallPage({super.key, required this.profile});
  final AppUser profile;

  @override
  State<VetCallPage> createState() => _VetCallPageState();
}

class _VetCallPageState extends State<VetCallPage> {
  late final Stream<List<VetCall>> _stream = widget.profile.isVet
      ? DbService.allCalls()
      : DbService.callsOf(widget.profile.uid);

  String _filter = 'new'; // vet: new | mine | all

  List<VetCall> _apply(List<VetCall> all) {
    if (!widget.profile.isVet) return all;
    switch (_filter) {
      case 'new':
        return all.where((c) => c.status == 'pending').toList();
      case 'mine':
        return all
            .where((c) => c.vetId == widget.profile.uid && c.status != 'done')
            .toList();
      default:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final vet = widget.profile.isVet;
    return Scaffold(
      appBar: AppBar(title: Text(vet ? 'Ирсэн дуудлагууд' : 'Малын эмчийн дуудлага')),
      floatingActionButton: vet
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CreateCallPage(profile: widget.profile),
                ),
              ),
              icon: const Icon(Icons.add_call),
              label: const Text('Дуудлага өгөх'),
            ),
      body: Column(
        children: [
          if (vet)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final f in const {
                    'new': 'Шинэ',
                    'mine': 'Миний',
                    'all': 'Бүгд',
                  }.entries)
                    ChoiceChip(
                      label: Text(f.value),
                      selected: _filter == f.key,
                      onSelected: (_) => setState(() => _filter = f.key),
                    ),
                ],
              ),
            ),
          Expanded(
            child: StreamBuilder<List<VetCall>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) return Center(child: Text('Алдаа: ${snap.error}'));
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = _apply(snap.data!);
                if (list.isEmpty) {
                  return Center(
                    child: Text(vet
                        ? 'Дуудлага алга.'
                        : 'Дуудлага өгөөгүй байна. "Дуудлага өгөх" дээр дарна уу.'),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 88),
                  children: [for (final c in list) _CallTile(call: c, profile: widget.profile)],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CallTile extends StatelessWidget {
  const _CallTile({required this.call, required this.profile});
  final VetCall call;
  final AppUser profile;

  @override
  Widget build(BuildContext context) {
    final who = call.animalName.isEmpty
        ? typeLabel(call.animalType)
        : '${typeLabel(call.animalType)} · ${call.animalName}';
    return Card(
      child: ListTile(
        leading: Icon(
          call.isUrgent ? Icons.priority_high : Icons.medical_services_outlined,
          color: call.isUrgent ? Colors.red : null,
        ),
        title: Text('$who · ${call.headCount} толгой'),
        subtitle: Text('${call.aimag}, ${call.location}\n${fmtDate(call.createdAt)}'),
        isThreeLine: true,
        trailing: Chip(
          label: Text(callStatusLabels[call.status] ?? call.status,
              style: const TextStyle(fontSize: 11)),
          side: BorderSide(color: statusColor(call.status)),
          visualDensity: VisualDensity.compact,
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CallDetailPage(callId: call.id, profile: profile),
          ),
        ),
      ),
    );
  }
}
