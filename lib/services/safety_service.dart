/// Emergency actions.
///
/// WARNING: nothing here contacts anyone yet. Both methods only wait and
/// return, so the screens can be tried out. Connect them to your server and to
/// the phone's dialler before anyone relies on this app.
abstract final class SafetyService {
  /// Sends the rider's location to MA'AK support.
  ///
  /// Throw an exception when the request fails. The emergency screen then
  /// tells the rider that no help is coming.
  static Future<void> sendSos() async {
    // TODO: send the location and trip to the server, and await its answer.
  }

  /// Calls the local emergency number.
  static Future<void> callEmergency() async {
    // TODO: open the dialler, for example with the url_launcher package.
  }
}
