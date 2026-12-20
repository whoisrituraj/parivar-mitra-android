import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_strings.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';
import 'language_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<dynamic>? future;
  final name = TextEditingController(),
      city = TextEditingController(),
      area = TextEditingController(),
      address = TextEditingController(),
      pincode = TextEditingController(),
      emergency = TextEditingController();
  bool loaded = false, busy = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    future ??= context.read<SessionController>().api.get('/me');
  }

  @override
  void dispose() {
    for (final c in [name, city, area, address, pincode, emergency]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> save(SessionController s) async {
    setState(() => busy = true);
    try {
      await s.api.patch('/me', body: {
        'full_name': name.text,
        'preferred_language': s.language,
        'city': city.text,
        'area': area.text,
        'address': address.text,
        'pincode': pincode.text,
        'emergency_phone': emergency.text
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppStrings.t(s.language, 'profileSaved'))));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(context.read<SessionController>().friendlyError(e))));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SessionController>();
    String t(String k) => AppStrings.t(s.language, k);
    return Scaffold(
        appBar: AppBar(title: Text(t('profile'))),
        body: FutureBuilder<dynamic>(
            future: future,
            builder: (c, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Padding(
                    padding: const EdgeInsets.all(18),
                    child: ErrorBox(snap.error.toString()));
              }
              final d = (snap.data as Map).cast<String, dynamic>();
              final u = (d['user'] as Map).cast<String, dynamic>();
              final p = (d['profile'] as Map?)?.cast<String, dynamic>() ?? {};
              if (!loaded) {
                loaded = true;
                name.text = u['full_name'] ?? '';
                city.text = p['city'] ?? 'Pune';
                area.text = p['area'] ?? '';
                address.text = p['address'] ?? '';
                pincode.text = p['pincode'] ?? '';
                emergency.text = p['emergency_phone'] ?? '';
              }
              return ListView(padding: const EdgeInsets.all(18), children: [
                PmCard(
                    child: Column(children: [
                  CircleAvatar(
                      radius: 34,
                      backgroundColor: PmColors.mint,
                      child: Text(
                          ((u['full_name'] ?? '').toString().trim().isEmpty
                              ? 'P'
                              : (u['full_name'])
                                  .toString()
                                  .trim()
                                  .characters
                                  .first
                                  .toUpperCase()),
                          style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0A8878)))),
                  const SizedBox(height: 10),
                  Text(u['full_name'] ?? '',
                      style: Theme.of(c)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900)),
                  Text(u['email'] ?? ''),
                  const SizedBox(height: 5),
                  Text(u['customer_code'] ?? '',
                      style: Theme.of(c).textTheme.bodySmall)
                ])),
                const SizedBox(height: 14),
                PmCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.language),
                        title: Text(t('language')),
                        subtitle: Text(AppStrings.labels[s.language] ??
                            AppStrings.labels['en']!),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          final selected = await LanguageScreen.open(context);
                          if (mounted && selected != null) {
                            await s.setLanguage(selected);
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(t('easyMode'),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text(t('easyModeHelp')),
                          value: s.easyMode,
                          onChanged: s.setEasyMode),
                      const SizedBox(height: 8),
                      TextField(
                          controller: name,
                          decoration: InputDecoration(labelText: t('name'))),
                      const SizedBox(height: 10),
                      TextField(
                          controller: city,
                          decoration: InputDecoration(labelText: t('city'))),
                      const SizedBox(height: 10),
                      TextField(
                          controller: area,
                          decoration: InputDecoration(labelText: t('area'))),
                      const SizedBox(height: 10),
                      TextField(
                          controller: address,
                          maxLines: 3,
                          decoration: InputDecoration(labelText: t('address'))),
                      const SizedBox(height: 10),
                      TextField(
                          controller: pincode,
                          decoration: InputDecoration(labelText: t('pincode'))),
                      const SizedBox(height: 10),
                      TextField(
                          controller: emergency,
                          decoration: InputDecoration(
                              labelText: t('emergencyContact'))),
                      const SizedBox(height: 14),
                      FilledButton(
                          onPressed: busy ? null : () => save(s),
                          child: Text(t('save')))
                    ])),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                    onPressed: s.logout,
                    icon: const Icon(Icons.logout),
                    label: Text(t('logout')))
              ]);
            }));
  }
}
