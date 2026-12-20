import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api_values.dart';
import '../core/app_strings.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';
import 'book_screen.dart';
import 'customer_detail_screen.dart';

class ServiceDetailScreen extends StatefulWidget {
  const ServiceDetailScreen(
      {super.key, required this.id, required this.summary});

  final int id;
  final Map summary;

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  late Future<dynamic> _details = _load();

  Future<dynamic> _load() =>
      context.read<SessionController>().api.get('/services/${widget.id}');

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    String t(String key) => AppStrings.t(session.language, key);
    return FutureBuilder<dynamic>(
      future: _details,
      builder: (context, snapshot) {
        final response = snapshot.data;
        final service = response is Map && response['service'] is Map
            ? response['service'] as Map
            : widget.summary;
        final title = AppStrings.service(
            session.language, service['title']?.toString() ?? '');
        final price = apiNumber(service['starting_price']);
        return Scaffold(
          appBar: AppBar(title: Text(t('viewDetails'))),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              PmIntro(title,
                  icon: Icons.volunteer_activism_outlined, color: PmColors.sky),
              const SizedBox(height: 12),
              if (snapshot.connectionState == ConnectionState.waiting)
                LinearProgressIndicator(semanticsLabel: t('loading')),
              if (snapshot.hasError) ...[
                ErrorBox(session.friendlyError(snapshot.error!)),
                TextButton(
                    onPressed: () => setState(() => _details = _load()),
                    child: Text(t('retry'))),
              ],
              PmCard(
                  child: Text((service['description'] ??
                          service['short_description'] ??
                          t('priceReview'))
                      .toString())),
              const SizedBox(height: 12),
              if (price != null && price > 0)
                PmCard(child: Text('${t('starting')} ${apiMoney(price)}')),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookScreen(
                          standalone: true, initialServiceId: widget.id),
                    )),
                child: Text(t('book')),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => openCustomerWebsite(context, '/locations'),
                child: Text(t('checkCoverage')),
              ),
            ],
          ),
        );
      },
    );
  }
}
