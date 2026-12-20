import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_strings.dart';
import '../core/api_values.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';
import 'book_screen.dart';
import 'voice_input_screen.dart';

class AiScreen extends StatefulWidget {
  final bool standalone;
  const AiScreen({super.key, this.standalone = false});
  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final text = TextEditingController();
  final messages = <Map<String, dynamic>>[];
  bool busy = false;
  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final msg = text.text.trim();
    if (msg.isEmpty || busy) return;
    setState(() {
      messages.add({'role': 'user', 'text': msg});
      text.clear();
      busy = true;
    });
    try {
      final s = context.read<SessionController>();
      final d = await s.api.post('/ai/chat', body: {'message': msg});
      if (!mounted) return;
      setState(() => messages.add({
            'role': 'ai',
            'text': d['reply'] ?? '',
            'actions': d['actions'] ?? []
          }));
    } catch (e) {
      if (mounted) {
        setState(() => messages.add({'role': 'error', 'text': e.toString()}));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> openVoice() async {
    final language = context.read<SessionController>().language;
    final transcript = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => VoiceInputScreen(language: language)),
    );
    if (!mounted || transcript == null) return;
    text.text = transcript;
    text.selection = TextSelection.collapsed(offset: transcript.length);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SessionController>();
    String t(String k) => AppStrings.t(s.language, k);
    final body = Column(children: [
      Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          color: PmColors.mint,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('askAi'),
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text('${t('emergency')} ${t('priceReview')}',
                style: Theme.of(context).textTheme.bodySmall)
          ])),
      Expanded(
          child: messages.isEmpty
              ? ListView(padding: const EdgeInsets.all(18), children: [
                  PmCard(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        const Icon(Icons.auto_awesome,
                            color: Color(0xFF0A8878), size: 30),
                        const SizedBox(height: 12),
                        Text(t('familyNeed'),
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900)),
                        const SizedBox(height: 8),
                        Text(t('aiPlaceholder'))
                      ]))
                ])
              : ListView.builder(
                  padding: const EdgeInsets.all(18),
                  itemCount: messages.length,
                  itemBuilder: (c, i) {
                    final m = messages[i];
                    final mine = m['role'] == 'user';
                    final err = m['role'] == 'error';
                    return Align(
                        alignment:
                            mine ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(13),
                            constraints: BoxConstraints(
                                maxWidth: MediaQuery.sizeOf(c).width * .82),
                            decoration: BoxDecoration(
                                color: mine
                                    ? PmColors.sky
                                    : err
                                        ? PmColors.rose
                                        : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: mine
                                    ? null
                                    : Border.all(color: PmColors.border)),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(m['text'] ?? '',
                                      style:
                                          const TextStyle(color: PmColors.ink)),
                                  if (!mine && !err)
                                    ..._actions(
                                        c, m['actions'] as List? ?? [], s)
                                ])));
                  })),
      SafeArea(
          top: false,
          child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              color: Colors.white,
              child: Row(children: [
                IconButton.filledTonal(
                    onPressed: openVoice, icon: const Icon(Icons.mic_none)),
                const SizedBox(width: 8),
                Expanded(
                    child: TextField(
                        controller: text,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => send(),
                        decoration: InputDecoration(
                            hintText: t('aiPlaceholder'), isDense: true))),
                const SizedBox(width: 8),
                IconButton.filled(
                    onPressed: busy ? null : send,
                    icon: busy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.send))
              ])))
    ]);
    return Scaffold(appBar: AppBar(title: Text(t('ai'))), body: body);
  }

  List<Widget> _actions(BuildContext c, List actions, SessionController s) {
    final out = <Widget>[];
    for (final a0 in actions) {
      final a = (a0 as Map).cast<String, dynamic>();
      if (a['type'] == 'service_recommendation' && a['service_id'] != null) {
        out.add(const SizedBox(height: 10));
        out.add(Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: PmColors.lime, borderRadius: BorderRadius.circular(12)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  AppStrings.service(
                      s.language, a['service_title']?.toString() ?? ''),
                  style: const TextStyle(fontWeight: FontWeight.w900)),
              if (a['starting_price'] != null)
                Text(apiMoney(a['starting_price'])),
              const SizedBox(height: 8),
              FilledButton(
                  onPressed: () => Navigator.push(
                      c,
                      MaterialPageRoute(
                          builder: (_) => BookScreen(
                              standalone: true,
                              initialServiceId: apiId(a['service_id']),
                              aiNote: a['original_message']?.toString()))),
                  child: Text(AppStrings.t(s.language, 'continue')))
            ])));
      }
    }
    return out;
  }
}
