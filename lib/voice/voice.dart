// Speech to text with the phone's own speech service.
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';

enum VoiceProblem { permission, language, offline, nothing, unavailable }

class Voice {
  final _speech = SpeechToText();
  List<String>? _locales;
  void Function(String text, bool done)? _onText;
  void Function(VoiceProblem)? _onProblem;
  bool _heard = false;

  /// Listens in [language] until a pause. [onText] gets the text so far and,
  /// once, the final text.
  Future<void> start(String language,
      {required void Function(String text, bool done) onText,
      required void Function(VoiceProblem) onProblem}) async {
    _onText = onText;
    _onProblem = onProblem;
    _heard = false;
    if (!(await Permission.microphone.request()).isGranted) {
      return _problem(VoiceProblem.permission);
    }
    try {
      final ready = await _speech.initialize(
        onError: (e) => _error(e.errorMsg),
        onStatus: (s) {
          // The last words may arrive a moment after the end.
          if (s == SpeechToText.doneStatus && !_heard) _problem(VoiceProblem.nothing);
        },
        options: [SpeechToText.androidNoBluetooth],
      );
      if (!ready) return _problem(VoiceProblem.unavailable);
      _locales ??= [for (final l in await _speech.locales()) l.localeId];
      if (_onText == null) return; // closed meanwhile
      await _speech.listen(
        onResult: (r) {
          final text = r.recognizedWords.trim();
          if (text.isEmpty) return;
          _heard = true;
          final tell = _onText;
          if (r.finalResult) _onText = _onProblem = null;
          tell?.call(text, r.finalResult);
        },
        listenOptions: SpeechListenOptions(
          localeId: _localeOf(language),
          listenMode: ListenMode.dictation,
          cancelOnError: true,
          pauseFor: const Duration(seconds: 3),
          listenFor: const Duration(seconds: 45),
        ),
      );
    } catch (_) {
      _problem(VoiceProblem.unavailable);
    }
  }

  /// Not every phone lists its languages, so a missing one is still tried.
  String _localeOf(String language) =>
      _locales!.where((l) => l.toLowerCase().startsWith(language)).firstOrNull ??
      switch (language) { 'lv' => 'lv-LV', 'ru' => 'ru-RU', _ => 'en-US' };

  /// Ends listening; what was heard still comes as the final text.
  Future<void> finish() => _speech.stop();

  Future<void> cancel() async {
    _onText = _onProblem = null;
    if (_speech.isAvailable) await _speech.cancel();
  }

  void _error(String code) => _problem(switch (code) {
        'error_permission' => VoiceProblem.permission,
        'error_language_not_supported' || 'error_language_unavailable' => VoiceProblem.language,
        'error_network' || 'error_network_timeout' || 'error_server' || //
        'error_server_disconnected' =>
          VoiceProblem.offline,
        'error_no_match' || 'error_speech_timeout' => VoiceProblem.nothing,
        _ => VoiceProblem.unavailable,
      });

  void _problem(VoiceProblem p) {
    final tell = _onProblem;
    _onText = _onProblem = null;
    tell?.call(p);
  }
}

/// Replaced in tests.
Voice voice = Voice();
