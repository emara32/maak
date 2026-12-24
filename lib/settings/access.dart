/// The accessibility choices that change the whole app.
class Access {
  const Access({
    this.textSize = 1,
    this.voiceSpeed = 1,
    this.on = const {screenReader, writtenCommunication},
  });

  // The names are saved on the phone and match the settings of the API.
  static const highContrast = 'high_contrast';
  static const reduceMotion = 'reduce_animations';
  static const screenReader = 'screen_reader_support';
  static const largeTargets = 'larger_touch_targets';
  static const simple = 'simplified_navigation';
  static const moreTime = 'extended_interaction_time';
  static const voiceGuidance = 'voice_guidance';
  static const spokenNotifications = 'spoken_notifications';
  static const visualNotifications = 'visual_notifications';
  static const writtenCommunication = 'written_communication';

  /// Small, default, large and extra large.
  static const textScales = [0.92, 1.0, 1.12, 1.25];

  /// 0 to 3, a place in [textScales].
  final int textSize;

  /// 0 slow, 1 normal, 2 fast.
  final int voiceSpeed;
  final Set<String> on;

  double get textScale => textScales[textSize];

  bool has(String choice) => on.contains(choice);
}
