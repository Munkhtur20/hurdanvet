import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService._();

  static User? get currentUser => FirebaseAuth.instance.currentUser;

  static Future<void> login(String email, String password) =>
      FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

  /// Бүртгэл үүсгээд users/{uid} профайлыг "herder" дүртэй бичнэ.
  /// "vet" дүрийг зөвхөн Firebase Console-оос гараар олгоно (Security Rules хориглоно).
  static Future<void> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String aimag,
  }) async {
    final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await FirebaseFirestore.instance
        .collection('users')
        .doc(cred.user!.uid)
        .set({
      'name': name.trim(),
      'phone': phone.trim(),
      'aimag': aimag,
      'role': 'herder',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> resetPassword(String email) =>
      FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());

  static Future<void> logout() => FirebaseAuth.instance.signOut();

  static String errorText(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'Имэйл хаяг буруу байна.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Имэйл эсвэл нууц үг буруу байна.';
        case 'email-already-in-use':
          return 'Энэ имэйл хаяг бүртгэлтэй байна.';
        case 'weak-password':
          return 'Нууц үг хамгийн багадаа 6 тэмдэгттэй байх ёстой.';
        case 'network-request-failed':
          return 'Интернет холболтоо шалгана уу.';
        default:
          return e.message ?? 'Алдаа гарлаа.';
      }
    }
    return e.toString();
  }
}
