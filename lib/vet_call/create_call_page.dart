import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants.dart';
import '../models/models.dart';
import '../services/db_service.dart';
import '../services/media_service.dart';

/// Малчин/уяач малын эмчийн дуудлага өгөх форм.
class CreateCallPage extends StatefulWidget {
  const CreateCallPage({super.key, required this.profile});
  final AppUser profile;

  @override
  State<CreateCallPage> createState() => _CreateCallPageState();
}

class _CreateCallPageState extends State<CreateCallPage> {
  final _form = GlobalKey<FormState>();
  final _head = TextEditingController(text: '1');
  final _location = TextEditingController();
  final _symptoms = TextEditingController();
  late String _aimag =
      aimags.contains(widget.profile.aimag) ? widget.profile.aimag : aimags.first;
  String _type = 'horse';
  String _urgency = 'normal';
  Animal? _animal;
  List<Animal> _myAnimals = const [];
  Uint8List? _photo;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    DbService.animalsOnce(widget.profile.uid).then((list) {
      if (mounted) setState(() => _myAnimals = list);
    }).catchError((_) {});
  }

  @override
  void dispose() {
    _head.dispose();
    _location.dispose();
    _symptoms.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final bytes = await MediaService.pick(source);
      if (bytes != null && mounted) setState(() => _photo = bytes);
    } catch (e) {
      _toast(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await DbService.createCall(
        owner: widget.profile,
        animalType: _type,
        animalName: _animal?.name ?? '',
        headCount: int.parse(_head.text.trim()),
        aimag: _aimag,
        location: _location.text.trim(),
        symptoms: _symptoms.text.trim(),
        urgency: _urgency,
        photo: _photo,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      _toast('Дуудлага илгээгдлээ.');
    } catch (e) {
      _toast('Илгээхэд алдаа гарлаа: $e');
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Дуудлага өгөх')),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_myAnimals.isNotEmpty) ...[
                DropdownButtonFormField<Animal?>(
                  value: _animal,
                  decoration:
                      const InputDecoration(labelText: 'Бүртгэлтэй мал (заавал биш)'),
                  items: [
                    const DropdownMenuItem<Animal?>(value: null, child: Text('— Сонгохгүй —')),
                    for (final a in _myAnimals)
                      DropdownMenuItem<Animal?>(
                        value: a,
                        child: Text('${a.name} (${typeLabel(a.type)})'),
                      ),
                  ],
                  onChanged: (a) => setState(() {
                    _animal = a;
                    if (a != null) _type = a.type;
                  }),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      value: _type,
                      decoration: const InputDecoration(labelText: 'Малын төрөл'),
                      items: [
                        for (final e in livestockTypes.entries)
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                      ],
                      onChanged: (v) => setState(() => _type = v ?? _type),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _head,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Толгой'),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        return (n == null || n < 1) ? '1+' : null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _aimag,
                decoration: const InputDecoration(labelText: 'Аймаг / хот'),
                items: [
                  for (final a in aimags) DropdownMenuItem(value: a, child: Text(a)),
                ],
                onChanged: (v) => setState(() => _aimag = v ?? _aimag),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _location,
                decoration: const InputDecoration(
                  labelText: 'Сум, баг, ойролцоох газар',
                  helperText: 'Эмч хаана очихыг тодорхой бичнэ үү',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Байршлаа оруулна уу' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _symptoms,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Шинж тэмдэг',
                  alignLabelWithHint: true,
                ),
                validator: (v) => (v == null || v.trim().length < 5)
                    ? 'Шинж тэмдгээ тодорхой бичнэ үү'
                    : null,
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: [
                  for (final e in urgencyLabels.entries)
                    ButtonSegment(value: e.key, label: Text(e.value)),
                ],
                selected: {_urgency},
                onSelectionChanged: (s) => setState(() => _urgency = s.first),
              ),
              const SizedBox(height: 12),
              if (_photo != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(_photo!, height: 180, fit: BoxFit.cover),
                ),
                const SizedBox(height: 8),
              ],
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Камер'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Зураг'),
                  ),
                  if (_photo != null)
                    TextButton(
                      onPressed: () => setState(() => _photo = null),
                      child: const Text('Зураг арилгах'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Анхаар: Амь насанд аюултай үед эмчтэй утсаар шууд холбогдоно уу. '
                'Апп нь яаралтай тусламжийн дуудлагыг орлохгүй.',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Дуудлага илгээх'),
              ),
            ],
          ),
        ),
      );
}
