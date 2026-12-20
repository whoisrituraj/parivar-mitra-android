import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_strings.dart';
import '../core/api_values.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';
import 'request_detail_screen.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});
  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  String view = 'all';
  Future<dynamic>? future;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    load();
  }

  void load() {
    future = context
        .read<SessionController>()
        .api
        .get('/requests', query: {'view': view});
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SessionController>();
    String t(String k) => AppStrings.t(s.language, k);
    return Scaffold(
        appBar: AppBar(title: Text(t('requests'))),
        body: Column(children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
              child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                      children: ['all', 'active', 'action', 'completed']
                          .map((x) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                  label: Text(x == 'all'
                                      ? t('all')
                                      : x == 'action'
                                          ? t('actionNeeded')
                                          : x == 'active'
                                              ? t('active')
                                              : t('completed')),
                                  selected: view == x,
                                  onSelected: (_) {
                                    setState(() {
                                      view = x;
                                      load();
                                    });
                                  })))
                          .toList()))),
          Expanded(
              child: FutureBuilder<dynamic>(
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
                    final rows =
                        ((snap.data as Map)['requests'] as List?) ?? [];
                    if (rows.isEmpty) return EmptyState(t('noRequests'));
                    return RefreshIndicator(
                        onRefresh: () async {
                          setState(load);
                          await future;
                        },
                        child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: rows.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 9),
                            itemBuilder: (c, i) {
                              final r =
                                  (rows[i] as Map).cast<String, dynamic>();
                              final id = apiId(r['id']);
                              return PmCard(
                                  onTap: id == null
                                      ? null
                                      : () => Navigator.push(
                                          c,
                                          MaterialPageRoute(
                                              builder: (_) =>
                                                  RequestDetailScreen(id: id))),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                  AppStrings.service(
                                                      s.language,
                                                      (r['service_title'] ?? '')
                                                          .toString()),
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w900)),
                                              const SizedBox(height: 4),
                                              Text(
                                                  '${r['request_code'] ?? ''} · ${r['area'] ?? r['city'] ?? ''}'),
                                              const SizedBox(height: 4),
                                              Text(
                                                  r['date'] ?? t('dateConfirm'),
                                                  style: Theme.of(c)
                                                      .textTheme
                                                      .bodySmall)
                                            ]),
                                        const SizedBox(height: 8),
                                        StatusPill(
                                            (r['status'] ?? 'new').toString(),
                                            label: AppStrings.status(
                                                s.language,
                                                (r['status'] ?? 'new')
                                                    .toString()))
                                      ]));
                            }));
                  }))
        ]));
  }
}
