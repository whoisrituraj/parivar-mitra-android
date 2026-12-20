import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';
import 'service_detail_screen.dart';

class ServicesScreen extends StatefulWidget {
  final bool standalone;
  const ServicesScreen({super.key, this.standalone = false});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  Future<dynamic>? _services;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _services ??= context.read<SessionController>().api.get('/services');
  }

  void _reload() {
    setState(() =>
        _services = context.read<SessionController>().api.get('/services'));
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    String t(String key) => AppStrings.t(session.language, key);
    return Scaffold(
      appBar: AppBar(title: Text(t('services'))),
      body: FutureBuilder<dynamic>(
        future: _services,
        builder: (context, snapshot) {
          final payload = snapshot.data;
          final data = payload is Map ? payload['services'] : null;
          final services =
              data is List ? data.whereType<Map>().toList() : <Map>[];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              PmIntro(t('services'),
                  subtitle: t('tagline'), color: PmColors.sky),
              const SizedBox(height: 14),
              if (snapshot.connectionState == ConnectionState.waiting)
                Semantics(
                  container: true,
                  liveRegion: true,
                  label: t('loading'),
                  child: ExcludeSemantics(
                    child: Column(children: [
                      for (var i = 0; i < 3; i++)
                        const Padding(
                            padding: EdgeInsets.only(bottom: 10),
                            child: _ServicePlaceholder()),
                    ]),
                  ),
                )
              else if (snapshot.hasError)
                PmCard(
                  color: PmColors.warm,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.warning_amber_outlined,
                          color: PmColors.forest, size: 30),
                      const SizedBox(height: 10),
                      Text(session.friendlyError(snapshot.error!),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(onPressed: _reload, child: Text(t('retry'))),
                    ],
                  ),
                )
              else if (services.isEmpty)
                PmCard(child: EmptyState(t('dashboardNoServices')))
              else
                for (final (index, service) in services.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child:
                        _serviceCard(context, session.language, service, index),
                  ),
            ],
          );
        },
      ),
    );
  }

  Widget _serviceCard(
      BuildContext context, String language, Map service, int index) {
    final id = int.tryParse('${service['id']}');
    final price = num.tryParse('${service['starting_price']}');
    final title = AppStrings.service(language, '${service['title'] ?? ''}');
    final description = (service['short_description'] ?? '').toString();
    const tones = [PmColors.mint, PmColors.warm, PmColors.sky, Colors.white];
    void open() {
      if (id == null) return;
      Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ServiceDetailScreen(id: id, summary: service),
          ));
    }

    return PmCard(
      color: tones[index % tones.length],
      onTap: id == null ? null : open,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              foregroundColor: PmColors.forest,
              child: Text('${service['icon'] ?? '✦'}'),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Text(title,
                    style: Theme.of(context).textTheme.titleMedium)),
          ]),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(description),
          ],
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton.icon(
                onPressed: id == null ? null : open,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: Text(AppStrings.t(language, 'viewDetails')),
              ),
              if (price != null)
                Text(
                    '${AppStrings.t(language, 'starting')} ₹${price.toStringAsFixed(0)}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ServicePlaceholder extends StatelessWidget {
  const _ServicePlaceholder();

  @override
  Widget build(BuildContext context) => PmCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, fraction) in const [0.46, 0.83, 0.26].indexed)
              Padding(
                padding: EdgeInsets.only(bottom: index < 2 ? 8 : 0),
                child: FractionallySizedBox(
                  widthFactor: fraction,
                  child: Container(
                    height: index == 0 ? 13 : 10,
                    decoration: BoxDecoration(
                      color: index == 2 ? PmColors.mint : PmColors.sky,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}
