// Rido-O Firebase wiring — proper stack: Firebase Auth (Phone OTP) +
// Cloud Firestore. The app's screens, designs and flows are NOT touched
// by this file; it only swaps the data source behind them.
//
// HOW TO TURN IT ON (after the Firebase project "Rido-O" exists):
//   1. Firebase Console: create project "Rido-O", enable Phone sign-in,
//      create a Cloud Firestore database, register Android app
//      com.ridoo.app, download google-services.json into android/app/.
//   2. Run: flutterfire configure   (generates lib/firebase_options.dart)
//   3. Set kUseFirebase = true below, and in android/app/build.gradle.kts
//      uncomment the google-services plugin line (see FIREBASE_SETUP.md).
// Until then kUseFirebase stays false and the app works exactly as today
// (demo OTP 1234, in-memory state). Nothing else changes.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Flip to true only after the Firebase project exists and
/// google-services.json is in android/app/ (see FIREBASE_SETUP.md).
const bool kUseFirebase = false;

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  static bool get useFirebase => kUseFirebase;

  String? _verificationId;
  String? lastError;

  /// Call once from main() before runApp. No-op while kUseFirebase is false.
  static Future<void> ensureInitialized() async {
    if (!kUseFirebase) return;
    // With google-services.json + the google-services Gradle plugin this
    // reads the Android config. After `flutterfire configure`, prefer:
    // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    await Firebase.initializeApp();
  }

  /// Pakistani numbers are typed as 03XXXXXXXXX — Firebase needs +92 form.
  static String toE164(String phone) {
    final p = phone.replaceAll(RegExp(r'[\s-]'), '');
    if (p.startsWith('+')) return p;
    if (p.startsWith('0')) return '+92${p.substring(1)}';
    if (p.startsWith('92')) return '+$p';
    return '+92$p';
  }

  /// Sends the real SMS code. Call when the OTP screen opens / on Resend.
  Future<void> sendOtp(String phone) async {
    lastError = null;
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: toE164(phone),
        verificationCompleted: (PhoneAuthCredential _) {},
        verificationFailed: (FirebaseAuthException e) {
          lastError = e.message ?? 'SMS could not be sent (${e.code})';
        },
        codeSent: (String verificationId, int? _) {
          _verificationId = verificationId;
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      lastError = e.toString();
    }
  }

  /// Checks the 4-digit SMS code the user typed. Returns true on success.
  Future<bool> verifyOtp(String smsCode) async {
    lastError = null;
    final vid = _verificationId;
    if (vid == null) {
      lastError = 'No code was sent yet. Tap Resend.';
      return false;
    }
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: vid,
        smsCode: smsCode,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      return true;
    } on FirebaseAuthException catch (e) {
      lastError = e.message ?? 'Wrong code. Try again. (${e.code})';
      return false;
    }
  }

  // ---- Cloud Firestore (replaces in-memory lists when enabled) ----
  // Collections: rides, drivers, deposits, complaints, notifications.
  CollectionReference<Map<String, dynamic>> get _rides =>
      FirebaseFirestore.instance.collection('rides');

  Future<void> saveRide(Map<String, dynamic> data) async {
    await _rides.add({...data, 'createdAt': FieldValue.serverTimestamp()});
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> ridesStream() {
    return _rides.orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> saveDriver(String phone, Map<String, dynamic> data) async {
    await FirebaseFirestore.instance
        .collection('drivers')
        .doc(phone)
        .set({...data, 'updatedAt': FieldValue.serverTimestamp()});
  }
}
