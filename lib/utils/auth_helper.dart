import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthHelper {
  /// Signs the user in using the **google_sign_in** 7.x API and returns a
  /// [UserCredential] from Firebase.
  static Future<UserCredential> signInWithGoogle() async {
    final GoogleSignIn signIn = GoogleSignIn.instance;

    // Ensure the plugin is initialised. In most apps the native
    // configuration (GoogleService-Info.plist / google-services.json)
    // already provides the client IDs, so this call is a no-op, but it
    // must be awaited before any other methods are used.
    await signIn.initialize();

    // Perform authentication.  On platforms that support
    // `authenticate` this will return an account directly.  On other
    // platforms we first try a lightweight (silent) authentication in case
    // the user is already signed in, falling back to an interactive request
    // if necessary.
    
    GoogleSignInAccount? account;
    if (signIn.supportsAuthenticate()) {
      account = await signIn.authenticate();
    } else {
      account =
          await signIn.attemptLightweightAuthentication() ?? await signIn.authenticate();
    }

    if (account == null) {
      // The lightweight call can return null; treat that as a cancellation.
      throw FirebaseAuthException(
        code: 'ERROR_ABORTED_BY_USER',
        message: 'Google sign in was cancelled or failed to complete.',
      );
    }

    // The new `authentication` object only exposes an ID token; if you need an
    // access token use [account.authorizationClient] and request the scopes you
    // require.
    final GoogleSignInAuthentication googleAuth = account.authentication;

    final OAuthCredential credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    return await FirebaseAuth.instance.signInWithCredential(credential);
  }

  static Future<void> googleSignOut() async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn.instance.signOut();
  }
}
