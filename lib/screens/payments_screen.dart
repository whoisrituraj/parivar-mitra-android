import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api_values.dart';
import '../core/app_strings.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';
import 'customer_detail_screen.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  late Future<dynamic> _payments;

  @override
  void initState() {
    super.initState();
    _payments = _load();
  }

  Future<dynamic> _load() =>
      context.read<SessionController>().api.get('/payments');

  void _retry() => setState(() => _payments = _load());

  @override
  Widget build(BuildContext context) {
    final language = context.watch<SessionController>().language;
    String t(String key) => AppStrings.t(language, key);

    return Scaffold(
      appBar: AppBar(title: Text(t('payments'))),
      body: FutureBuilder<dynamic>(
        future: _payments,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data;
          if (snapshot.hasError || data is! Map) {
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                ErrorBox(snapshot.error?.toString() ?? t('noPayments')),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: _retry, child: Text(t('retry'))),
              ],
            );
          }
          final invoices = (data['invoices'] as List?)?.whereType<Map>() ?? [];
          final payments = (data['payments'] as List?)?.whereType<Map>() ?? [];
          final due = invoices.fold<num>(
            0,
            (sum, invoice) =>
                sum + (apiNumber(invoice['outstanding_amount']) ?? 0),
          );
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              PmIntro(
                apiMoney(due),
                subtitle: t('due'),
                color: PmColors.mint,
                icon: Icons.account_balance_wallet_outlined,
              ),
              const SizedBox(height: 20),
              SectionTitle(t('invoices')),
              const SizedBox(height: 10),
              if (invoices.isEmpty) PmCard(child: EmptyState(t('noInvoices'))),
              for (final invoice in invoices)
                _FinanceCard(
                  reference: invoice['invoice_no']?.toString() ?? '',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (detailContext) => CustomerDetailScreen(
                          title: t('invoiceDetails'),
                          heading: apiMoney(invoice['total']),
                          subtitle: invoice['invoice_no']?.toString(),
                          icon: Icons.receipt_long_outlined,
                          rows: [
                            (
                              t('status'),
                              AppStrings.status(
                                  language, invoice['status']?.toString() ?? '')
                            ),
                            (
                              t('recordedPayments'),
                              apiMoney(invoice['amount_paid'])
                            ),
                            (t('due'), apiMoney(invoice['outstanding_amount'])),
                            (
                              t('dueDate'),
                              invoice['due_date']?.toString() ?? ''
                            )
                          ],
                          actionLabel: apiId(invoice['id']) != null
                              ? t('openWebsite')
                              : null,
                          action: apiId(invoice['id']) != null
                              ? () => openCustomerWebsite(detailContext,
                                  "/payments/invoice/${apiId(invoice['id'])}")
                              : null,
                        ),
                      )),
                  description: AppStrings.service(
                      language, invoice['service_title']?.toString() ?? ''),
                  status: invoice['status']?.toString() ?? '',
                  language: language,
                  amount: apiMoney(invoice['total']),
                  detail: (apiNumber(invoice['outstanding_amount']) ?? 0) > 0
                      ? '${apiMoney(invoice['outstanding_amount'])} ${t('due')}'
                      : null,
                ),
              const SizedBox(height: 20),
              SectionTitle(t('paymentHistory')),
              const SizedBox(height: 10),
              if (payments.isEmpty) PmCard(child: EmptyState(t('noPayments'))),
              for (final payment in payments)
                _FinanceCard(
                  reference: payment['payment_no']?.toString() ?? '',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (detailContext) => CustomerDetailScreen(
                          title: t('paymentDetails'),
                          heading: apiMoney(payment['amount']),
                          subtitle: payment['payment_no']?.toString(),
                          icon: Icons.receipt_long_outlined,
                          rows: [
                            (
                              t('status'),
                              AppStrings.status(
                                  language, payment['status']?.toString() ?? '')
                            ),
                            (
                              t('invoices'),
                              payment['invoice_no']?.toString() ?? ''
                            ),
                            (
                              t('date'),
                              (payment['received_at'] ?? payment['created_at'])
                                      ?.toString() ??
                                  ''
                            )
                          ],
                        ),
                      )),
                  description: payment['method']?.toString() ?? '',
                  status: payment['status']?.toString() ?? '',
                  language: language,
                  amount: apiMoney(payment['amount']),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FinanceCard extends StatelessWidget {
  const _FinanceCard({
    required this.reference,
    required this.description,
    required this.status,
    required this.language,
    required this.amount,
    this.detail,
    this.onTap,
  });

  final String reference, description, status, language, amount;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: PmCard(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(reference, style: Theme.of(context).textTheme.titleMedium),
              if (description.isNotEmpty) Text(description),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(amount, style: Theme.of(context).textTheme.titleLarge),
                  if (status.isNotEmpty)
                    StatusPill(status,
                        label: AppStrings.status(language, status)),
                ],
              ),
              if (detail != null) Text(detail!),
            ],
          ),
        ),
      );
}
