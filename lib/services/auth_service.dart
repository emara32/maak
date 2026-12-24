/// Signs people in.
///
/// Nothing here talks to a server yet: every method finishes at once, so the
/// screens after sign-in can be tried. Before launch, connect
/// [signInWithGoogle] to the `google_sign_in` package and your own server.
abstract final class AuthService {
  static Future<void> signInWithGoogle() async {}
}
