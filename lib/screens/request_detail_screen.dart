import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_strings.dart';
import '../core/api_values.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';
import 'book_screen.dart';
import 'customer_detail_screen.dart';

class RequestDetailScreen extends StatefulWidget {
  final int id;
  const RequestDetailScreen({super.key, required this.id});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  Future<dynamic>? future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    future ??=
        context.read<SessionController>().api.get('/requests/${widget.id}');
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    String t(String key) => AppStrings.t(session.language, key);

    return Scaffold(
      appBar: AppBar(title: Text(t('viewDetails'))),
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
          final request = (data['request'] as Map).cast<String, dynamic>();
          final timeline = (data['timeline'] as List?) ?? [];
          final invoices = (data['invoices'] as List?) ?? [];
          final completion = data['completion_report'] as Map?;
          final appointments =
              (data['appointments'] as List?)?.whereType<Map>() ?? [];
          final documents =
              (data['documents'] as List?)?.whereType<Map>() ?? [];

          final quotedTotal = apiNumber(request['quoted_total']) ?? 0;

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              PmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.service(session.language,
                              (request['service_title'] ?? '').toString()),
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        StatusPill((request['status'] ?? 'new').toString(),
                            label: AppStrings.status(session.language,
                                (request['status'] ?? 'new').toString())),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      (request['request_code'] ?? '').toString(),
                      style: const TextStyle(
                          color: Color(0xFF0A8878),
                          fontWeight: FontWeight.w700),
                    ),
                    const Divider(height: 24),
                    _row(Icons.person_outline,
                        (request['requested_for_name'] ?? '').toString()),
                    _row(
                      Icons.location_on_outlined,
                      '${request['address'] ?? ''}, ${request['area'] ?? ''}, ${request['city'] ?? ''}',
                    ),
                    _row(Icons.schedule,
                        (request['date'] ?? t('dateConfirm')).toString()),
                    if (quotedTotal > 0)
                      _row(Icons.currency_rupee,
                          '${quotedTotal.toStringAsFixed(0)} ${t('estimated')}'),
                    if ((request['status'] ?? '').toString() ==
                        'completed') ...[
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final result = await session.api
                              .get('/requests/${widget.id}/repeat');
                          if (!context.mounted) return;
                          final draft =
                              (result['draft'] as Map).cast<String, dynamic>();
                          final serviceId = apiId(draft['service_id']);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BookScreen(
                                  standalone: true,
                                  initialServiceId: serviceId),
                            ),
                          );
                        },
                        icon: const Icon(Icons.replay),
                        label: Text(t('bookAgain')),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              PmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(t('timeline')),
                    const SizedBox(height: 12),
                    if (timeline.isEmpty)
                      EmptyState(t('serviceUpdates'))
                    else
                      ...timeline.reversed.map((item) {
                        final entry = (item as Map).cast<String, dynamic>();
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: const BoxDecoration(
                                      color: Color(0xFF0A8878),
                                      shape: BoxShape.circle),
                                ),
                                Container(
                                    width: 2,
                                    height: 48,
                                    color: PmColors.border),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        AppStrings.status(
                                            session.language,
                                            (entry['status'] ?? 'new')
                                                .toString()),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800)),
                                    if ((entry['notes'] ?? '')
                                        .toString()
                                        .isNotEmpty)
                                      Text((entry['notes'] ?? '').toString()),
                                    Text((entry['created_at'] ?? '').toString(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                  ],
                ),
              ),
              if (appointments.isNotEmpty) ...[
                const SizedBox(height: 14),
                SectionTitle(t('appointments')),
                for (final item in appointments)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: PmCard(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CustomerDetailScreen(
                              title: t('appointments'),
                              heading: item['title']?.toString() ??
                                  t('appointments'),
                              icon: Icons.event_outlined,
                              rows: [
                                (
                                  t('status'),
                                  AppStrings.status(session.language,
                                      item['status']?.toString() ?? '')
                                ),
                                (t('date'), item['start_at']?.toString() ?? ''),
                                (
                                  t('address'),
                                  item['location']?.toString() ?? ''
                                ),
                              ],
                            ),
                          )),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                            item['title']?.toString() ?? t('appointments')),
                        subtitle: Text(item['start_at']?.toString() ?? ''),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    ),
                  ),
              ],
              if (documents.isNotEmpty) ...[
                const SizedBox(height: 14),
                SectionTitle(t('documents')),
                const SizedBox(height: 8),
                PmCard(
                    child: Column(children: [
                  for (final item in documents)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.description_outlined),
                      title: Text(
                          item['original_name']?.toString() ?? t('documents')),
                      subtitle: Text(item['created_at']?.toString() ?? ''),
                    ),
                  OutlinedButton(
                      onPressed: () => openCustomerWebsite(
                          context, '/customer/requests/${widget.id}'),
                      child: Text(t('openWebsite'))),
                ])),
              ],
              if (invoices.isNotEmpty) ...[
                const SizedBox(height: 14),
                PmCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(t('invoices')),
                      const SizedBox(height: 10),
                      ...invoices.map((item) {
                        final invoice = (item as Map).cast<String, dynamic>();
                        final total = apiMoney(invoice['total']);
                        final due = apiMoney(invoice['outstanding_amount']);
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text((invoice['invoice_no'] ?? '').toString()),
                          subtitle: Text(
                              '${AppStrings.status(session.language, (invoice['status'] ?? '').toString())} · $total'),
                          trailing: Text('$due ${t('due')}'),
                        );
                      }),
                    ],
                  ),
                ),
              ],
              if (completion != null) ...[
                const SizedBox(height: 14),
                PmCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(t('completionReport')),
                      const SizedBox(height: 8),
                      Text((completion['summary'] ?? '').toString()),
                      if ((completion['proof_summary'] ?? '')
                          .toString()
                          .isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text((completion['proof_summary'] ?? '').toString()),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _row(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: PmColors.forest),
          const SizedBox(width: 9),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
