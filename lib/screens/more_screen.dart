import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_strings.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';
import 'requests_screen.dart';
import 'family_screen.dart';
import 'notifications_screen.dart';
import 'payments_screen.dart';
import 'family_summary_screen.dart';
import 'profile_screen.dart';
import 'customer_detail_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    String t(String key) => AppStrings.t(session.language, key);

    final items = <({IconData icon, String label, Widget screen})>[
      (
        icon: Icons.receipt_long_outlined,
        label: t('requests'),
        screen: const RequestsScreen()
      ),
      (
        icon: Icons.family_restroom,
        label: t('family'),
        screen: const FamilyScreen()
      ),
      (
        icon: Icons.payments_outlined,
        label: t('payments'),
        screen: const PaymentsScreen()
      ),
      (
        icon: Icons.notifications_none,
        label: t('notifications'),
        screen: const NotificationsScreen()
      ),
      (
        icon: Icons.summarize_outlined,
        label: t('summary'),
        screen: const FamilySummaryScreen()
      ),
      (
        icon: Icons.support_agent_outlined,
        label: t('support'),
        screen: CustomerDetailScreen(
          title: t('support'),
          heading: t('support'),
          icon: Icons.support_agent_outlined,
          actionLabel: t('openWebsite'),
          action: () => openCustomerWebsite(context, '/contact'),
          rows: [(t('email'), 'support@parivarmitra.com')],
        ),
      ),
      (
        icon: Icons.person_outline,
        label: t('profile'),
        screen: const ProfileScreen()
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(t('more'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PmIntro(t('profile'), subtitle: t('easyModeHelp')),
          const SizedBox(height: 8),
          ...items.map((item) {
            return Card(
              child: ListTile(
                minVerticalPadding: 16,
                leading: CircleAvatar(
                  backgroundColor: PmColors.mint,
                  child: Icon(item.icon, color: PmColors.forest),
                ),
                title: Text(item.label,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => item.screen),
                ),
              ),
            );
          }),
          Card(
              child: ListTile(
            leading: const Icon(Icons.policy_outlined),
            title: Text(session.language == 'hi'
                ? 'गोपनीयता नीति'
                : session.language == 'mr'
                    ? 'गोपनीयता धोरण'
                    : 'Privacy Policy'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => launchUrl(
                Uri.parse('https://parivarmitra.com/privacy-policy'),
                mode: LaunchMode.externalApplication),
          )),
          Card(
              child: ListTile(
            leading: const Icon(Icons.fact_check_outlined),
            title: Text(session.language == 'hi'
                ? 'नियम और शर्तें'
                : session.language == 'mr'
                    ? 'नियम व अटी'
                    : 'Terms & Conditions'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => launchUrl(
                Uri.parse('https://parivarmitra.com/terms-and-conditions'),
                mode: LaunchMode.externalApplication),
          )),
          Card(
              child: ListTile(
            leading: const Icon(Icons.person_remove_outlined),
            title: Text(session.language == 'hi'
                ? 'खाता हटाने का अनुरोध'
                : session.language == 'mr'
                    ? 'खाते हटविण्याची विनंती'
                    : 'Request account deletion'),
            subtitle: const Text('Verify your identity on the website'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => launchUrl(
                Uri.parse('https://parivarmitra.com/account-deletion'),
                mode: LaunchMode.externalApplication),
          )),
        ],
      ),
    );
  }
}
