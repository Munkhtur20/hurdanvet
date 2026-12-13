import 'package:cloud_firestore/cloud_firestore.dart';

typedef Snap = DocumentSnapshot<Map<String, dynamic>>;

String _s(Map<String, dynamic> m, String k) => (m[k] ?? '') as String;
List<String> _strs(Map<String, dynamic> m, String k) =>
    ((m[k] as List?) ?? const []).map((e) => e.toString()).toList();
DateTime? _dt(Map<String, dynamic> m, String k) {
  final v = m[k];
  return v is Timestamp ? v.toDate() : null;
}

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.phone,
    required this.aimag,
    required this.role,
  });

  final String uid;
  final String name;
  final String phone;
  final String aimag;
  final String role; // 'herder' | 'vet'

  bool get isVet => role == 'vet';

  factory AppUser.fromDoc(Snap d) {
    final m = d.data() ?? {};
    return AppUser(
      uid: d.id,
      name: _s(m, 'name'),
      phone: _s(m, 'phone'),
      aimag: _s(m, 'aimag'),
      role: m['role'] == 'vet' ? 'vet' : 'herder',
    );
  }
}

class Animal {
  const Animal({
    this.id = '',
    required this.ownerId,
    required this.name,
    required this.type,
    this.ageYears,
    this.weightKg,
    this.isRacehorse = false,
    this.notes = '',
  });

  final String id;
  final String ownerId;
  final String name;
  final String type;
  final int? ageYears;
  final double? weightKg;
  final bool isRacehorse;
  final String notes;

  factory Animal.fromDoc(Snap d) {
    final m = d.data() ?? {};
    return Animal(
      id: d.id,
      ownerId: _s(m, 'ownerId'),
      name: _s(m, 'name'),
      type: _s(m, 'type'),
      ageYears: (m['ageYears'] as num?)?.toInt(),
      weightKg: (m['weightKg'] as num?)?.toDouble(),
      isRacehorse: m['isRacehorse'] == true,
      notes: _s(m, 'notes'),
    );
  }

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'name': name,
        'type': type,
        'ageYears': ageYears,
        'weightKg': weightKg,
        'isRacehorse': isRacehorse,
        'notes': notes,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

class ScheduleItem {
  const ScheduleItem({
    required this.id,
    required this.title,
    required this.kind,
    required this.animalTypes,
    required this.months,
    required this.note,
  });

  final String id;
  final String title;
  final String kind; // 'vaccine' | 'treatment'
  final List<String> animalTypes;
  final List<int> months;
  final String note;

  factory ScheduleItem.fromDoc(Snap d) {
    final m = d.data() ?? {};
    return ScheduleItem(
      id: d.id,
      title: _s(m, 'title'),
      kind: _s(m, 'kind'),
      animalTypes: _strs(m, 'animalTypes'),
      months: ((m['months'] as List?) ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
      note: _s(m, 'note'),
    );
  }
}

class Guide {
  const Guide({
    required this.id,
    required this.order,
    required this.category,
    required this.title,
    required this.summary,
    required this.content,
  });

  final String id;
  final int order;
  final String category;
  final String title;
  final String summary;
  final String content;

  factory Guide.fromDoc(Snap d) {
    final m = d.data() ?? {};
    return Guide(
      id: d.id,
      order: (m['order'] as num?)?.toInt() ?? 0,
      category: _s(m, 'category'),
      title: _s(m, 'title'),
      summary: _s(m, 'summary'),
      content: _s(m, 'content'),
    );
  }
}

class VetCall {
  const VetCall({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.ownerPhone,
    required this.animalType,
    required this.animalName,
    required this.headCount,
    required this.aimag,
    required this.location,
    required this.symptoms,
    required this.urgency,
    required this.status,
    required this.vetId,
    required this.vetName,
    required this.mediaId,
    required this.createdAt,
  });

  final String id;
  final String ownerId;
  final String ownerName;
  final String ownerPhone;
  final String animalType;
  final String animalName;
  final int headCount;
  final String aimag;
  final String location;
  final String symptoms;
  final String urgency;
  final String status;
  final String vetId;
  final String vetName;
  final String mediaId;
  final DateTime? createdAt;

  bool get isUrgent => urgency == 'urgent';

  factory VetCall.fromDoc(Snap d) {
    final m = d.data() ?? {};
    return VetCall(
      id: d.id,
      ownerId: _s(m, 'ownerId'),
      ownerName: _s(m, 'ownerName'),
      ownerPhone: _s(m, 'ownerPhone'),
      animalType: _s(m, 'animalType'),
      animalName: _s(m, 'animalName'),
      headCount: (m['headCount'] as num?)?.toInt() ?? 1,
      aimag: _s(m, 'aimag'),
      location: _s(m, 'location'),
      symptoms: _s(m, 'symptoms'),
      urgency: _s(m, 'urgency'),
      status: _s(m, 'status'),
      vetId: _s(m, 'vetId'),
      vetName: _s(m, 'vetName'),
      mediaId: _s(m, 'mediaId'),
      createdAt: _dt(m, 'createdAt'),
    );
  }
}

class Treatment {
  const Treatment({
    required this.vetName,
    required this.diagnosis,
    required this.notes,
    required this.createdAt,
  });

  final String vetName;
  final String diagnosis;
  final String notes;
  final DateTime? createdAt;

  factory Treatment.fromDoc(Snap d) {
    final m = d.data() ?? {};
    return Treatment(
      vetName: _s(m, 'vetName'),
      diagnosis: _s(m, 'diagnosis'),
      notes: _s(m, 'notes'),
      createdAt: _dt(m, 'createdAt'),
    );
  }
}
