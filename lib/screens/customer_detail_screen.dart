import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_strings.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';

class CustomerDetailScreen extends StatelessWidget {
  const CustomerDetailScreen({
    super.key,
    required this.title,
    required this.heading,
    required this.icon,
    required this.rows,
    this.subtitle,
    this.action,
    this.actionLabel,
  });

  final String title, heading;
  final String? subtitle, actionLabel;
  final IconData icon;
  final List<(String, String)> rows;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            PmIntro(heading, subtitle: subtitle, icon: icon),
            const SizedBox(height: 14),
            for (final (label, value) in rows)
              if (value.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: PmCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label,
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(value),
                      ],
                    ),
                  ),
                ),
            if (action != null && actionLabel != null) ...[
              const SizedBox(height: 8),
              FilledButton(onPressed: action, child: Text(actionLabel!)),
            ],
          ],
        ),
      );
}

Future<void> openCustomerWebsite(BuildContext context, String path) async {
  final uri = Uri.https('parivarmitra.com', path);
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (_) {
    // Show the same recovery message if the device cannot open its browser.
  }
  if (!context.mounted) return;
  final language = context.read<SessionController>().language;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(AppStrings.t(language, 'websiteUnavailable'))),
  );
}
