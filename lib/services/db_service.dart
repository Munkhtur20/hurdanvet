import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/seed_data.dart';
import '../models/models.dart';
import 'media_service.dart';

/// Cloud Firestore-той харилцах бүх CRUD үйлдэл энд төвлөрнө.
class DbService {
  DbService._();

  static final _fs = FirebaseFirestore.instance;

  // ---------- users ----------
  static Stream<AppUser?> userStream(String uid) => _fs
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((d) => d.exists ? AppUser.fromDoc(d) : null);

  // ---------- schedules, guides ----------
  static Stream<List<ScheduleItem>> schedules() => _fs
      .collection('schedules')
      .snapshots()
      .map((s) => s.docs.map(ScheduleItem.fromDoc).toList());

  static Stream<List<Guide>> guides() =>
      _fs.collection('guides').snapshots().map((s) {
        final list = s.docs.map(Guide.fromDoc).toList();
        list.sort((a, b) => a.order.compareTo(b.order));
        return list;
      });

  // ---------- animals ----------
  static Stream<List<Animal>> animalsOf(String uid) => _fs
          .collection('animals')
          .where('ownerId', isEqualTo: uid)
          .snapshots()
          .map((s) {
        final list = s.docs.map(Animal.fromDoc).toList();
        list.sort((a, b) => a.name.compareTo(b.name));
        return list;
      });

  static Future<List<Animal>> animalsOnce(String uid) async {
    final s =
        await _fs.collection('animals').where('ownerId', isEqualTo: uid).get();
    return s.docs.map(Animal.fromDoc).toList();
  }

  static Future<void> addAnimal(Animal a) =>
      _fs.collection('animals').add(a.toMap());

  static Future<void> deleteAnimal(String id) =>
      _fs.collection('animals').doc(id).delete();

  // ---------- vetCalls ----------
  static Stream<List<VetCall>> callsOf(String uid) => _fs
          .collection('vetCalls')
          .where('ownerId', isEqualTo: uid)
          .snapshots()
          .map((s) {
        final list = s.docs.map(VetCall.fromDoc).toList();
        _sortNewest(list);
        return list;
      });

  static Stream<List<VetCall>> allCalls() => _fs
          .collection('vetCalls')
          .orderBy('createdAt', descending: true)
          .limit(100)
          .snapshots()
          .map((s) => s.docs.map(VetCall.fromDoc).toList());

  static Stream<VetCall?> callStream(String id) => _fs
      .collection('vetCalls')
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? VetCall.fromDoc(d) : null);

  static void _sortNewest(List<VetCall> list) {
    list.sort((a, b) {
      final ta = a.createdAt?.millisecondsSinceEpoch ?? 1 << 50;
      final tb = b.createdAt?.millisecondsSinceEpoch ?? 1 << 50;
      return tb.compareTo(ta);
    });
  }

  /// Дуудлага үүсгэнэ. Зураг байвал эхлээд media-д хадгалж ID-г нь дуудлагад холбоно.
  static Future<void> createCall({
    required AppUser owner,
    required String animalType,
    required String animalName,
    required int headCount,
    required String aimag,
    required String location,
    required String symptoms,
    required String urgency,
    Uint8List? photo,
  }) async {
    final ref = _fs.collection('vetCalls').doc();
    var mediaId = '';
    if (photo != null) {
      mediaId = await MediaService.save(photo, kind: 'call', parentId: ref.id);
    }
    await ref.set({
      'ownerId': owner.uid,
      'ownerName': owner.name,
      'ownerPhone': owner.phone,
      'animalType': animalType,
      'animalName': animalName,
      'headCount': headCount,
      'aimag': aimag,
      'location': location,
      'symptoms': symptoms,
      'urgency': urgency,
      'status': 'pending',
      'vetId': '',
      'vetName': '',
      'mediaId': mediaId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> setCallStatus(
    String callId,
    String status,
    AppUser vet,
  ) =>
      _fs.collection('vetCalls').doc(callId).update({
        'status': status,
        'vetId': vet.uid,
        'vetName': vet.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  /// Эмчилгээний тэмдэглэл бичээд дуудлагыг "done" болгоно (нэг batch).
  static Future<void> completeCall({
    required VetCall call,
    required AppUser vet,
    required String diagnosis,
    required String notes,
  }) {
    final batch = _fs.batch();
    batch.set(_fs.collection('treatments').doc(), {
      'callId': call.id,
      'ownerId': call.ownerId,
      'vetId': vet.uid,
      'vetName': vet.name,
      'diagnosis': diagnosis,
      'notes': notes,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(_fs.collection('vetCalls').doc(call.id), {
      'status': 'done',
      'vetId': vet.uid,
      'vetName': vet.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return batch.commit();
  }

  // ---------- treatments ----------
  /// ownerId-г заавал шүүнэ: Security Rules хандалтыг ownerId-аар шалгадаг.
  static Stream<List<Treatment>> treatmentsFor(String callId, String ownerId) =>
      _fs
          .collection('treatments')
          .where('callId', isEqualTo: callId)
          .where('ownerId', isEqualTo: ownerId)
          .snapshots()
          .map((s) => s.docs.map(Treatment.fromDoc).toList());

  // ---------- seed ----------
  static Future<void> seed() async {
    final batch = _fs.batch();
    for (final g in seedGuides) {
      final data = Map<String, dynamic>.from(g)..remove('id');
      batch.set(_fs.collection('guides').doc(g['id'] as String), data);
    }
    for (final s in seedSchedules) {
      final data = Map<String, dynamic>.from(s)..remove('id');
      batch.set(_fs.collection('schedules').doc(s['id'] as String), data);
    }
    await batch.commit();
  }
}
