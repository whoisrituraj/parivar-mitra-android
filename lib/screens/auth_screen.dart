import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_strings.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';
import 'language_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  int step = 0;
  final email = TextEditingController();
  final code = TextEditingController();
  final name = TextEditingController();
  bool consent = false;
  @override
  void dispose() {
    email.dispose();
    code.dispose();
    name.dispose();
    super.dispose();
  }

  String t(SessionController s, String k) => AppStrings.t(s.language, k);
  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const DecoratedBox(
            decoration: BoxDecoration(gradient: PmColors.masthead)),
        title: Row(children: [
          const PmLogo(),
          const SizedBox(width: 10),
          Flexible(
              child: Text(t(session, 'app'), overflow: TextOverflow.ellipsis)),
        ]),
        actions: [
          IconButton(
            tooltip: t(session, 'language'),
            icon: const Icon(Icons.language),
            onPressed: () async {
              final selected = await LanguageScreen.open(context);
              if (mounted && selected != null) {
                await session.setLanguage(selected);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (step == 0) ...[
                  PmIntro(
                    t(session, 'familyHelpTitle'),
                    subtitle: t(session, 'tagline'),
                    icon: Icons.favorite_border,
                    color: PmColors.lime,
                  ),
                  const SizedBox(height: 16),
                ],
                PmCard(
                  color: step == 0 ? Colors.white : PmColors.mint,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: _step(context, session),
                  ),
                ),
                if (step == 0) ...[
                  const SizedBox(height: 16),
                  Text(t(session, 'emailOnly'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _step(BuildContext context, SessionController s) {
    if (step == 0) {
      return Column(
          key: const ValueKey(0),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t(s, 'secure'),
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Text(t(s, 'signIn')),
            const SizedBox(height: 18),
            TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: InputDecoration(
                    labelText: t(s, 'email'),
                    prefixIcon: const Icon(Icons.alternate_email))),
            if (s.error != null) ...[
              const SizedBox(height: 10),
              ErrorBox(s.error!)
            ],
            const SizedBox(height: 14),
            FilledButton.icon(
                onPressed: s.busy
                    ? null
                    : () async {
                        if (await s.requestOtp(email.text)) {
                          if (mounted) setState(() => step = 1);
                        }
                      },
                icon: s.busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.mail_outline),
                label: Text(t(s, 'sendCode')))
          ]);
    }
    if (step == 1) {
      return Column(
          key: const ValueKey(1),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t(s, 'otpTitle'),
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(t(s, 'otpHelp')),
            const SizedBox(height: 5),
            Text(s.authEmail ?? '',
                style: const TextStyle(
                    fontWeight: FontWeight.w700, color: Color(0xFF0A8878))),
            const SizedBox(height: 18),
            TextField(
                controller: code,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 28,
                    letterSpacing: 10,
                    fontWeight: FontWeight.w800),
                decoration: InputDecoration(
                    counterText: '', labelText: t(s, 'sixDigitCode'))),
            if (s.error != null) ...[
              const SizedBox(height: 10),
              ErrorBox(s.error!)
            ],
            const SizedBox(height: 14),
            FilledButton(
                onPressed: s.busy
                    ? null
                    : () async {
                        final result = await s.verifyOtp(code.text);
                        if (result == 'profile' && mounted) {
                          setState(() => step = 2);
                        }
                      },
                child: Text(t(s, 'verify'))),
            TextButton(
                onPressed: s.busy
                    ? null
                    : () async {
                        if (await s.requestOtp(s.authEmail ?? email.text)) {
                          code.clear();
                        }
                      },
                child: Text(t(s, 'resend'))),
            TextButton(
                onPressed: () => setState(() => step = 0),
                child: Text(t(s, 'email')))
          ]);
    }
    return Column(
        key: const ValueKey(2),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t(s, 'newProfile'),
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 18),
          TextField(
              controller: name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                  labelText: t(s, 'name'),
                  prefixIcon: const Icon(Icons.person_outline))),
          const SizedBox(height: 10),
          CheckboxListTile(
              value: consent,
              onChanged: (v) => setState(() => consent = v ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(t(s, 'terms'))),
          if (s.error != null) ...[
            const SizedBox(height: 10),
            ErrorBox(s.error!)
          ],
          const SizedBox(height: 10),
          FilledButton(
              onPressed: s.busy || !consent
                  ? null
                  : () async {
                      await s.completeProfile(name.text);
                    },
              child: Text(t(s, 'finish')))
        ]);
  }
}
