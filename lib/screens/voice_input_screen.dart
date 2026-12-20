import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../core/app_strings.dart';
import '../widgets/pm_widgets.dart';

class VoiceInputScreen extends StatefulWidget {
  const VoiceInputScreen({super.key, required this.language});

  final String language;

  @override
  State<VoiceInputScreen> createState() => _VoiceInputScreenState();
}

class _VoiceInputScreenState extends State<VoiceInputScreen> {
  final _speech = SpeechToText();
  final _transcript = TextEditingController();
  bool _starting = false;
  bool _listening = false;
  bool _unavailable = false;

  @override
  void dispose() {
    _speech.cancel();
    _transcript.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    setState(() {
      _starting = true;
      _unavailable = false;
    });
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (mounted && (status == 'done' || status == 'notListening')) {
            setState(() => _listening = false);
          }
        },
        onError: (_) {
          if (mounted) {
            setState(() {
              _listening = false;
              _unavailable = true;
            });
          }
        },
      );
      if (!mounted) return;
      if (!available) {
        setState(() => _unavailable = true);
        return;
      }
      await _speech.listen(
        listenOptions: SpeechListenOptions(localeId: '${widget.language}_IN'),
        onResult: (result) {
          if (!mounted) return;
          setState(() {
            _transcript.text = result.recognizedWords;
            if (result.finalResult) _listening = false;
          });
        },
      );
      if (mounted) setState(() => _listening = _speech.isListening);
    } catch (_) {
      if (mounted) setState(() => _unavailable = true);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppStrings.t(widget.language, key);
    return Scaffold(
      appBar: AppBar(title: Text(t('voiceInput'))),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          PmIntro(t('voiceInput'),
              subtitle: t('voiceHelp'),
              color: PmColors.sky,
              icon: Icons.mic_none),
          const SizedBox(height: 14),
          PmCard(
            color: PmColors.lime,
            child: Center(
              child: IconButton.filled(
                tooltip: t(_listening ? 'stopRecording' : 'voice'),
                onPressed: _starting ? null : _toggle,
                icon: Icon(_listening ? Icons.stop : Icons.mic_none),
              ),
            ),
          ),
          if (_unavailable) ...[
            const SizedBox(height: 12),
            ErrorBox(t('voiceUnavailable'))
          ],
          const SizedBox(height: 14),
          TextField(
            controller: _transcript,
            onChanged: (_) => setState(() {}),
            enabled: !_listening,
            maxLines: 4,
            decoration: InputDecoration(labelText: t('transcript')),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _listening || _transcript.text.trim().isEmpty
                ? null
                : () => Navigator.pop(context, _transcript.text.trim()),
            icon: const Icon(Icons.arrow_forward),
            label: Text(t('useTranscript')),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t('cancel'))),
        ],
      ),
    );
  }
}
