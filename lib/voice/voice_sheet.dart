// Listens and shows the words as they are heard. The text can be corrected or
// typed, so the feature also works where the phone doesn't know the language.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart' show openAppSettings;

import '../common/messages.dart';
import '../theme/app_theme.dart';
import '../theme/layout.dart';
import 'voice.dart';

/// The text, or null when closed. With [text] it opens for correcting.
Future<String?> askByVoice(BuildContext context,
        {required String title, required String example, String? text}) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => VoiceSheet(title: title, example: example, text: text),
    );

class VoiceSheet extends StatefulWidget {
  const VoiceSheet({super.key, required this.title, required this.example, this.text});
  final String title;
  final String example;
  final String? text;

  @override
  State<VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends State<VoiceSheet> {
  late final _text = TextEditingController(text: widget.text);
  bool _listening = false;
  VoiceProblem? _problem;

  @override
  void initState() {
    super.initState();
    if (widget.text == null) WidgetsBinding.instance.addPostFrameCallback((_) => _listen());
  }

  @override
  void dispose() {
    unawaited(voice.cancel());
    _text.dispose();
    super.dispose();
  }

  void _listen() {
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _listening = true;
      _problem = null;
      _text.clear();
    });
    unawaited(voice.start(
      Localizations.localeOf(context).languageCode,
      onText: (text, done) {
        if (!mounted) return;
        setState(() => _text.text = text);
        if (done) Navigator.pop(context, text);
      },
      onProblem: (p) {
        if (!mounted) return;
        setState(() {
          _listening = false;
          _problem = p;
        });
      },
    ));
  }

  void _stop() {
    if (_text.text.isEmpty) {
      unawaited(voice.cancel());
      setState(() => _listening = false);
    } else {
      unawaited(voice.finish());
    }
  }

  void _use() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final problem = switch (_problem) {
      null => null,
      VoiceProblem.permission => l.voiceNoPermission,
      VoiceProblem.language => l.voiceNoLanguage,
      VoiceProblem.offline => l.msgNeedsInternet,
      VoiceProblem.nothing => l.voiceNothing,
      VoiceProblem.unavailable => l.voiceUnavailable,
    };
    return SingleChildScrollView(
      padding: sheetPadding(context),
      child: SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.title, style: context.text.titleLarge),
          const SizedBox(height: 4),
          Text(widget.example, style: context.text.bodySmall),
          const SizedBox(height: 14),
          TextField(
            controller: _text,
            readOnly: _listening,
            minLines: 2,
            maxLines: 5,
            maxLength: 300,
            style: context.text.titleMedium,
            decoration: InputDecoration(
                hintText: _listening ? l.voiceListening : l.voiceType, counterText: ''),
            onChanged: (_) => setState(() {}),
          ),
          if (problem != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(problem, style: context.text.bodyMedium?.copyWith(color: c.error)),
            ),
          if (_problem == VoiceProblem.permission)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: openAppSettings, child: Text(l.openSettings)),
            ),
          const SizedBox(height: 16),
          Row(children: [
            Semantics(
              button: true,
              label: _listening ? l.voiceStop : l.voiceSpeak,
              excludeSemantics: true,
              child: Material(
                color: _listening ? c.plate : c.ink,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _listening ? _stop : _listen,
                  child: SizedBox(
                      width: 60,
                      height: 60,
                      child: Icon(_listening ? Icons.stop : Icons.mic,
                          color: _listening ? Colors.white : c.surface, size: 30)),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: FilledButton(
                  onPressed: _listening || _text.text.trim().isEmpty ? null : _use,
                  child: Text(l.voiceContinue)),
            ),
          ]),
          const SizedBox(height: 14),
          Text(l.voiceNote, style: context.text.bodySmall),
        ]),
      ),
    );
  }
}
