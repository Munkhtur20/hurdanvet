import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../models/models.dart';
import '../services/db_service.dart';

/// Уяач, малчны өөрийн мал, хурдан морины бүртгэл.
class AnimalsPage extends StatefulWidget {
  const AnimalsPage({super.key, required this.profile});
  final AppUser profile;

  @override
  State<AnimalsPage> createState() => _AnimalsPageState();
}

class _AnimalsPageState extends State<AnimalsPage> {
  late final Stream<List<Animal>> _stream = DbService.animalsOf(widget.profile.uid);

  Future<void> _add() async {
    final animal = await showModalBottomSheet<Animal>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AnimalForm(ownerId: widget.profile.uid),
    );
    if (animal == null) return;
    try {
      await DbService.addAnimal(animal);
    } catch (e) {
      _toast('Хадгалахад алдаа гарлаа: $e');
    }
  }

  Future<void> _delete(Animal a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Устгах уу?'),
        content: Text('"${a.name}" бүртгэлийг устгана.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Болих')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Устгах')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await DbService.deleteAnimal(a.id);
    } catch (e) {
      _toast('Устгахад алдаа гарлаа: $e');
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Миний мал')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _add,
          icon: const Icon(Icons.add),
          label: const Text('Мал нэмэх'),
        ),
        body: StreamBuilder<List<Animal>>(
          stream: _stream,
          builder: (context, snap) {
            if (snap.hasError) return Center(child: Text('Алдаа: ${snap.error}'));
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final list = snap.data!;
            if (list.isEmpty) {
              return const Center(child: Text('Бүртгэлтэй мал алга. "Мал нэмэх" дээр дарна уу.'));
            }
            return ListView(
              padding: const EdgeInsets.only(bottom: 88),
              children: [
                for (final a in list)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        a.isRacehorse ? Icons.emoji_events : Icons.pets,
                        color: a.isRacehorse ? Colors.amber.shade700 : null,
                      ),
                      title: Text(a.name),
                      subtitle: Text([
                        typeLabel(a.type),
                        if (a.isRacehorse) 'Хурдан морь',
                        if (a.ageYears != null) '${a.ageYears} настай',
                        if (a.weightKg != null) '${a.weightKg} кг',
                      ].join(' · ')),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(a),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
}

class _AnimalForm extends StatefulWidget {
  const _AnimalForm({required this.ownerId});
  final String ownerId;

  @override
  State<_AnimalForm> createState() => _AnimalFormState();
}

class _AnimalFormState extends State<_AnimalForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _weight = TextEditingController();
  final _notes = TextEditingController();
  String _type = 'horse';
  bool _racehorse = false;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _weight.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      Animal(
        ownerId: widget.ownerId,
        name: _name.text.trim(),
        type: _type,
        ageYears: int.tryParse(_age.text.trim()),
        weightKg: double.tryParse(_weight.text.trim().replaceAll(',', '.')),
        isRacehorse: _type == 'horse' && _racehorse,
        notes: _notes.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
            16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Мал бүртгэх',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Нэр / дугаар'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Нэр оруулна уу' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _type,
                  decoration: const InputDecoration(labelText: 'Төрөл'),
                  items: [
                    for (final e in livestockTypes.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) => setState(() => _type = v ?? _type),
                ),
                if (_type == 'horse')
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Хурдан морь'),
                    value: _racehorse,
                    onChanged: (v) => setState(() => _racehorse = v),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _age,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Нас'),
                        validator: (v) => (v == null ||
                                v.trim().isEmpty ||
                                int.tryParse(v.trim()) != null)
                            ? null
                            : 'Тоо оруулна уу',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _weight,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Жин (кг)'),
                        validator: (v) => (v == null ||
                                v.trim().isEmpty ||
                                double.tryParse(v.trim().replaceAll(',', '.')) != null)
                            ? null
                            : 'Тоо оруулна уу',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notes,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Тэмдэглэл'),
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _save, child: const Text('Хадгалах')),
              ],
            ),
          ),
        ),
      );
}
