import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:rides_sharing/components/app_logger.dart';

/// Holds verified account data returned from Google + Firebase Sign-In.
class GoogleAuthResult {
  const GoogleAuthResult({
    required this.firebaseUser,
    required this.firebaseIdToken,
    required this.googleIdToken,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.accessToken,
    this.photoUrl,
  });

  final User firebaseUser;
  final String? firebaseIdToken;
  final String googleIdToken;
  final String? accessToken;
  final String email;
  final String firstName;
  final String lastName;
  final String? photoUrl;
}

/// Centralized Google + Firebase Authentication service (`google_sign_in` v7 API).
class GoogleAuthService extends GetxService {
  /// Paste the Web OAuth client ID (`client_type: 3`) from your updated
  /// `android/app/google-services.json` (Firebase Console → Auth → Google →
  /// Web SDK configuration). Required on Android so Google returns an `idToken`.
  static const String serverClientId = '';

  static const List<String> _scopes = <String>['email', 'profile'];

  bool _isInitialized = false;

  Future<void> _ensureInitialized() async {
    if (_isInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: serverClientId.isNotEmpty ? serverClientId : null,
    );
    _isInitialized = true;
  }

  /// Launches Google Sign-In, signs in to Firebase Auth, and returns account details.
  /// Returns `null` if the user cancels the account picker.
  Future<GoogleAuthResult?> signInWithGoogle() async {
    await _ensureInitialized();

    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate(scopeHint: _scopes);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      printMessage('⚠️ GoogleSignInException: ${e.code} - ${e.description}');
      rethrow;
    }

    final googleAuth = account.authentication;
    final idToken = googleAuth.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError(
        'Google Sign-In did not return an idToken. '
        'Add your SHA-1 fingerprint in Firebase Console, re-download '
        'google-services.json, and set GoogleAuthService.serverClientId.',
      );
    }

    String? accessToken;
    try {
      final clientAuth = await account.authorizationClient
          .authorizationForScopes(_scopes);
      accessToken = clientAuth?.accessToken;
    } catch (e) {
      printMessage('⚠️ Could not fetch optional Google access token: $e');
    }

    final credential = GoogleAuthProvider.credential(
      idToken: idToken,
      accessToken: accessToken,
    );

    final userCredential =
        await FirebaseAuth.instance.signInWithCredential(credential);
    final user = userCredential.user;
    if (user == null) {
      throw StateError('Firebase sign-in returned a null user.');
    }

    final firebaseIdToken = await user.getIdToken();
    final fullName = (account.displayName ?? user.displayName ?? '').trim();
    final nameParts =
        fullName.isEmpty ? <String>[] : fullName.split(RegExp(r'\s+'));
    final firstName = nameParts.isNotEmpty ? nameParts.first : '';
    final lastName =
        nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    return GoogleAuthResult(
      firebaseUser: user,
      firebaseIdToken: firebaseIdToken,
      googleIdToken: idToken,
      accessToken: accessToken,
      email: account.email.isNotEmpty ? account.email : (user.email ?? ''),
      firstName: firstName,
      lastName: lastName,
      photoUrl: account.photoUrl ?? user.photoURL,
    );
  }

  /// Signs out from both Google and Firebase Auth.
  Future<void> signOut() async {
    try {
      await _ensureInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      printMessage('⚠️ Google signOut error: $e');
    }
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      printMessage('⚠️ Firebase signOut error: $e');
    }
  }
}
