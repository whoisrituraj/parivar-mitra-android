import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_strings.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';
import 'family_entry_screen.dart';

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  Future<dynamic>? future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    future ??= context.read<SessionController>().api.get('/family');
  }

  void refresh() {
    setState(() {
      future = context.read<SessionController>().api.get('/family');
    });
  }

  Future<void> openEntry({required bool property}) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FamilyEntryScreen(property: property)),
    );
    if (saved == true && mounted) refresh();
  }

  Future<void> addPerson() => openEntry(property: false);
  Future<void> addProperty() => openEntry(property: true);

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    String t(String key) => AppStrings.t(session.language, key);

    return Scaffold(
      appBar: AppBar(title: Text(t('family'))),
      body: FutureBuilder<dynamic>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(18),
              child: ErrorBox(snapshot.error.toString()),
            );
          }

          final data = (snapshot.data as Map).cast<String, dynamic>();
          final people = (data['people'] as List?) ?? [];
          final properties = (data['properties'] as List?) ?? [];

          return RefreshIndicator(
            onRefresh: () async {
              refresh();
              await future;
            },
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                SectionTitle(
                  t('people'),
                  trailing: IconButton.filledTonal(
                      onPressed: addPerson, icon: const Icon(Icons.add)),
                ),
                const SizedBox(height: 10),
                PmCard(
                  child: people.isEmpty
                      ? EmptyState(t('familyEmpty'))
                      : Column(
                          children: people.map((item) {
                            final person =
                                (item as Map).cast<String, dynamic>();
                            final personName =
                                (person['name'] ?? '?').toString();
                            final area = (person['area'] ?? '').toString();
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                  child: Text(personName
                                      .substring(0, 1)
                                      .toUpperCase())),
                              title: Text(personName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              subtitle: Text(
                                  '${person['relationship'] ?? t('familyDefault')}${area.isNotEmpty ? ' · $area' : ''}'),
                            );
                          }).toList(),
                        ),
                ),
                const SizedBox(height: 18),
                SectionTitle(
                  t('properties'),
                  trailing: IconButton.filledTonal(
                      onPressed: addProperty, icon: const Icon(Icons.add)),
                ),
                const SizedBox(height: 10),
                PmCard(
                  child: properties.isEmpty
                      ? EmptyState(t('propertyEmpty'))
                      : Column(
                          children: properties.map((item) {
                            final property =
                                (item as Map).cast<String, dynamic>();
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const CircleAvatar(
                                  child: Icon(Icons.home_outlined)),
                              title: Text(
                                (property['property_name'] ?? '').toString(),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800),
                              ),
                              subtitle: Text(
                                (property['address'] ?? '').toString(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
