import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  // The result goes back to the screen that opened the picker.
  static Future<String?> open(BuildContext context) => Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (_) => const LanguageScreen()),
      );
  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  late String selected = context.read<SessionController>().language;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    String t(String key) => AppStrings.t(session.language, key);
    return Scaffold(
      appBar: AppBar(title: Text(t('language'))),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          PmIntro(t('chooseLanguage'),
              subtitle: t('languageHelp'), icon: Icons.language),
          const SizedBox(height: 14),
          RadioGroup<String>(
            groupValue: selected,
            onChanged: (value) {
              if (value != null) setState(() => selected = value);
            },
            child: Column(
              children: [
                for (final language in AppStrings.supported)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PmCard(
                      padding: EdgeInsets.zero,
                      child: RadioListTile<String>(
                        value: language,
                        title: Text(AppStrings.labels[language]!),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, selected),
            icon: const Icon(Icons.arrow_forward),
            label: Text(t('done')),
          ),
        ],
      ),
    );
  }
}
