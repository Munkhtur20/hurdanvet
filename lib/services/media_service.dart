import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Firebase Storage ашиглахгүйгээр зургийг шахаж Firestore-ийн `media`
/// collection-д Blob хэлбэрээр хадгална (Spark үнэгүй төлөвлөгөөнд нийцнэ).
/// Firestore document 1 MB хязгаартай тул нэг зураг 700 KB-аас бага байна.
class MediaService {
  MediaService._();

  static const maxBytes = 700 * 1024;
  static final _picker = ImagePicker();

  /// Зураг сонгож хэмжээг багасгана. Хэт том бол Exception шиднэ.
  static Future<Uint8List?> pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 65,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.length > maxBytes) {
      throw Exception('Зураг ${maxBytes ~/ 1024} KB-аас том байна. Өөр зураг сонгоно уу.');
    }
    return bytes;
  }

  /// media/{auto-id} документ үүсгэж ID-г буцаана.
  static Future<String> save(
    Uint8List bytes, {
    required String kind,
    required String parentId,
  }) async {
    final ref = FirebaseFirestore.instance.collection('media').doc();
    await ref.set({
      'kind': kind,
      'ownerId': FirebaseAuth.instance.currentUser!.uid,
      'parentId': parentId,
      'mime': 'image/jpeg',
      'data': Blob(bytes),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  static Future<Uint8List?> load(String id) async {
    final d = await FirebaseFirestore.instance.collection('media').doc(id).get();
    final blob = d.data()?['data'];
    return blob is Blob ? blob.bytes : null;
  }
}

/// media ID-аар зургийг харуулна.
class MediaImage extends StatelessWidget {
  const MediaImage({super.key, required this.mediaId, this.height = 200});
  final String mediaId;
  final double height;

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
        future: MediaService.load(mediaId),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return SizedBox(
              height: height,
              child: const Center(child: CircularProgressIndicator()),
            );
          }
          final bytes = snap.data;
          if (bytes == null) {
            return SizedBox(
              height: height,
              child: const Center(child: Text('Зураг олдсонгүй')),
            );
          }
          return ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(bytes, height: height, fit: BoxFit.cover),
          );
        },
      );
}
