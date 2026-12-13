import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../models/models.dart';
import '../services/db_service.dart';
import '../services/media_service.dart';
import 'vet_call_page.dart' show fmtDate, statusColor;

/// Дуудлагын дэлгэрэнгүй, төлөвийн урсгал, эмчийн үйлдлүүд.
class CallDetailPage extends StatefulWidget {
  const CallDetailPage({super.key, required this.callId, required this.profile});
  final String callId;
  final AppUser profile;

  @override
  State<CallDetailPage> createState() => _CallDetailPageState();
}

class _CallDetailPageState extends State<CallDetailPage> {
  late final Stream<VetCall?> _stream = DbService.callStream(widget.callId);
  bool _busy = false;

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      _toast('Алдаа гарлаа: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _complete(VetCall call) async {
    final diagnosis = TextEditingController();
    final notes = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Эмчилгээний тэмдэглэл'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: diagnosis,
                decoration: const InputDecoration(labelText: 'Онош'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notes,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Хийсэн эмчилгээ, зөвлөгөө',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false), child: const Text('Болих')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true), child: const Text('Хадгалах')),
        ],
      ),
    );
    final d = diagnosis.text.trim();
    final n = notes.text.trim();
    diagnosis.dispose();
    notes.dispose();
    if (ok != true) return;
    if (d.isEmpty) {
      _toast('Онош хоосон байна.');
      return;
    }
    await _run(() => DbService.completeCall(
          call: call,
          vet: widget.profile,
          diagnosis: d,
          notes: n,
        ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Дуудлагын мэдээлэл')),
        body: StreamBuilder<VetCall?>(
          stream: _stream,
          builder: (context, snap) {
            if (snap.hasError) return Center(child: Text('Алдаа: ${snap.error}'));
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final call = snap.data;
            if (call == null) return const Center(child: Text('Дуудлага олдсонгүй.'));
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _statusFlow(call),
                const SizedBox(height: 16),
                _info('Мал',
                    '${typeLabel(call.animalType)}'
                    '${call.animalName.isEmpty ? '' : ' · ${call.animalName}'}'
                    ' · ${call.headCount} толгой'),
                _info('Байршил', '${call.aimag}, ${call.location}'),
                _info('Шинж тэмдэг', call.symptoms),
                _info('Яаралтай байдал', urgencyLabels[call.urgency] ?? call.urgency),
                _info('Огноо', fmtDate(call.createdAt)),
                if (widget.profile.isVet) ...[
                  _info('Малчин', call.ownerName),
                  _info('Утас', call.ownerPhone),
                ],
                if (call.vetName.isNotEmpty) _info('Малын эмч', call.vetName),
                if (call.mediaId.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  MediaImage(mediaId: call.mediaId, height: 220),
                ],
                const SizedBox(height: 16),
                ..._vetActions(call),
                if (call.status == 'done') _treatments(call),
              ],
            );
          },
        ),
      );

  Widget _info(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
            SelectableText(value.isEmpty ? '—' : value,
                style: const TextStyle(fontSize: 16)),
          ],
        ),
      );

  Widget _statusFlow(VetCall call) {
    final current = callStatuses.indexOf(call.status);
    return Row(
      children: [
        for (var i = 0; i < callStatuses.length; i++)
          Expanded(
            child: Column(
              children: [
                Icon(
                  i <= current ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: i <= current ? statusColor(callStatuses[i]) : Colors.grey,
                ),
                const SizedBox(height: 4),
                Text(
                  callStatusLabels[callStatuses[i]]!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
      ],
    );
  }

  List<Widget> _vetActions(VetCall call) {
    if (!widget.profile.isVet) return const [];
    final mine = call.vetId == widget.profile.uid;
    Widget? button;
    if (call.status == 'pending') {
      button = FilledButton(
        onPressed: _busy
            ? null
            : () => _run(() => DbService.setCallStatus(call.id, 'accepted', widget.profile)),
        child: const Text('Дуудлага хүлээн авах'),
      );
    } else if (call.status == 'accepted' && mine) {
      button = FilledButton(
        onPressed: _busy
            ? null
            : () => _run(() => DbService.setCallStatus(call.id, 'onTheWay', widget.profile)),
        child: const Text('Замдаа гарлаа'),
      );
    } else if (call.status == 'onTheWay' && mine) {
      button = FilledButton(
        onPressed: _busy ? null : () => _complete(call),
        child: const Text('Эмчилгээ дууссан'),
      );
    }
    return button == null ? const [] : [button];
  }

  Widget _treatments(VetCall call) => StreamBuilder<List<Treatment>>(
        stream: DbService.treatmentsFor(call.id, call.ownerId),
        builder: (context, snap) {
          final list = snap.data ?? const <Treatment>[];
          if (list.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text('Эмчилгээний тэмдэглэл',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              for (final t in list)
                Card(
                  margin: const EdgeInsets.only(top: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Онош: ${t.diagnosis}',
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        if (t.notes.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(t.notes),
                        ],
                        const SizedBox(height: 4),
                        Text('${t.vetName} · ${fmtDate(t.createdAt)}',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      );
}
