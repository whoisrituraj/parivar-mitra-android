import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_strings.dart';
import '../core/api_values.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';

class FamilySummaryScreen extends StatefulWidget {
  const FamilySummaryScreen({super.key});
  @override
  State<FamilySummaryScreen> createState() => _FamilySummaryScreenState();
}

class _FamilySummaryScreenState extends State<FamilySummaryScreen> {
  Future<dynamic>? future;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    future ??= context.read<SessionController>().api.get('/family-summary');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SessionController>();
    String t(String k) => AppStrings.t(s.language, k);
    return Scaffold(
        appBar: AppBar(title: Text(t('summary'))),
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
              final activity = (d['activity'] as List?) ?? [],
                  follow = (d['follow_ups'] as List?) ?? [];
              return ListView(padding: const EdgeInsets.all(18), children: [
                Text(d['month'] ?? '',
                    style: Theme.of(c).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900, color: PmColors.ink)),
                const SizedBox(height: 4),
                Text(t('summary')),
                const SizedBox(height: 14),
                GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.35,
                    children: [
                      _kpi(c, t('completed'), d['completed_services'] ?? 0),
                      _kpi(c, t('active'), d['active_services'] ?? 0),
                      _kpi(c, t('upcoming'), d['upcoming'] ?? 0),
                      _kpi(c, t('recordedPayments'),
                          apiMoney(d['recorded_payments']))
                    ]),
                const SizedBox(height: 18),
                SectionTitle(t('recentRequests')),
                const SizedBox(height: 10),
                PmCard(
                    child: activity.isEmpty
                        ? EmptyState(t('noActivity'))
                        : Column(
                            children: activity.map((e) {
                            final x = (e as Map).cast<String, dynamic>();
                            return ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                    AppStrings.service(s.language,
                                        (x['service_title'] ?? '').toString()),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                                subtitle: Text(
                                    '${x['request_code']} · ${x['updated_at']}'),
                                trailing: StatusPill(
                                    (x['status'] ?? 'new').toString(),
                                    label: AppStrings.status(s.language,
                                        (x['status'] ?? 'new').toString())));
                          }).toList())),
                const SizedBox(height: 18),
                SectionTitle(t('followUps')),
                const SizedBox(height: 10),
                PmCard(
                    child: follow.isEmpty
                        ? EmptyState(t('noFollowUps'))
                        : Column(
                            children: follow.map((e) {
                            final x = (e as Map).cast<String, dynamic>();
                            return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.schedule,
                                    color: Color(0xFF0A8878)),
                                title: Text(
                                    (x['service_title'] ?? '')
                                            .toString()
                                            .isNotEmpty
                                        ? AppStrings.service(
                                            s.language,
                                            (x['service_title'] ?? '')
                                                .toString())
                                        : t('followUpDefault'),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                                subtitle: Text(x['follow_up_notes'] ?? ''));
                          }).toList())),
                const SizedBox(height: 18),
                PmCard(
                    child: Text(t('aiPromise'),
                        textAlign: TextAlign.center,
                        style: Theme.of(c).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: PmColors.forest)))
              ]);
            }));
  }

  Widget _kpi(BuildContext c, String l, dynamic v) => PmCard(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
            Text('$v',
                style: Theme.of(c)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(l, style: Theme.of(c).textTheme.bodySmall)
          ]));
}
