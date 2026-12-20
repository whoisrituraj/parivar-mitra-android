import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';
import 'ai_screen.dart';
import 'book_screen.dart';
import 'notifications_screen.dart';
import 'request_detail_screen.dart';
import 'services_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<dynamic>? _home;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _home ??= context.read<SessionController>().api.get('/home');
  }

  Future<void> _refresh() async {
    final request = context.read<SessionController>().api.get('/home');
    setState(() => _home = request);
    try {
      await request;
    } catch (_) {
      // FutureBuilder renders the error and retry action.
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    String t(String key) => AppStrings.t(session.language, key);

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const DecoratedBox(
            decoration: BoxDecoration(gradient: PmColors.masthead)),
        title: Row(
          children: [
            const PmLogo(),
            const SizedBox(width: 10),
            Expanded(child: Text(t('app'), overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: t('notifications'),
            icon: const Icon(Icons.notifications_none),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<dynamic>(
        future: _home,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return Center(
                child: CircularProgressIndicator(semanticsLabel: t('loading')));
          }
          if (snapshot.hasError) {
            return ListView(
              padding: const EdgeInsets.all(22),
              children: [
                ErrorBox(session.friendlyError(snapshot.error!)),
                const SizedBox(height: 12),
                FilledButton(onPressed: _refresh, child: Text(t('retry'))),
              ],
            );
          }
          final data = snapshot.data as Map? ?? const {};
          final summary = data['summary'] as Map? ?? const {};
          final alerts = _rows(data['alerts']);
          final services = _rows(data['quick_services']);
          final requests = _rows(data['recent_requests']);
          final name = (data['greeting_name'] ?? '')
              .toString()
              .trim()
              .split(RegExp(r'\s+'))
              .first;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: PmColors.masthead,
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(30)),
                  ),
                  child: _DashboardWidth(
                    padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          name.isEmpty ? t('hello') : '${t('hello')}, $name',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 5),
                        Text(t('familyNeed'),
                            style: const TextStyle(color: PmColors.mint)),
                        const SizedBox(height: 18),
                        _AiFeature(
                          title: t('familyHelpTitle'),
                          description: t('familyHelpDescription'),
                          action: t('askAi'),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) =>
                                    const AiScreen(standalone: true)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _DashboardWidth(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionTitle(t('dashboardActivity')),
                      const SizedBox(height: 8),
                      _TileLayout(
                        children: [
                          _Metric(label: t('active'), value: summary['active']),
                          _Metric(
                              label: t('actionNeeded'),
                              value: summary['action_needed'],
                              color: PmColors.warm),
                          _Metric(
                              label: t('completed'),
                              value: summary['completed']),
                        ],
                      ),
                      if (alerts.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        SectionTitle(t('actionNeeded')),
                        const SizedBox(height: 8),
                        for (final alert in alerts)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: PmCard(
                              color: PmColors.warm,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(alert['title']?.toString() ?? '',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium),
                                  Text(alert['message']?.toString() ?? ''),
                                ],
                              ),
                            ),
                          ),
                      ],
                      const SizedBox(height: 18),
                      SectionTitle(
                        t('quickServices'),
                        trailing: TextButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) =>
                                    const ServicesScreen(standalone: true)),
                          ),
                          child: Text(t('viewAll')),
                        ),
                      ),
                      if (services.isNotEmpty)
                        _TileLayout(
                          children: [
                            for (final (index, service)
                                in services.take(3).indexed)
                              _serviceTile(
                                  context, session.language, service, index),
                          ],
                        )
                      else
                        PmCard(child: EmptyState(t('dashboardNoServices'))),
                      const SizedBox(height: 18),
                      SectionTitle(t('recentRequests')),
                      const SizedBox(height: 8),
                      if (requests.isEmpty)
                        PmCard(child: EmptyState(t('noRequests'))),
                      for (final request in requests)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child:
                              _requestTile(context, session.language, request),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Map> _rows(dynamic value) =>
      value is List ? value.whereType<Map>().toList() : const [];

  Widget _serviceTile(
      BuildContext context, String language, Map service, int index) {
    final title = (service['title'] ?? '').toString();
    final id = int.tryParse('${service['id']}');
    final icon = switch (title.toLowerCase()) {
      String text when text.contains('hospital') =>
        Icons.local_hospital_outlined,
      String text when text.contains('elder') => Icons.favorite_border,
      String text when text.contains('medicine') => Icons.medication_outlined,
      _ => Icons.room_service_outlined,
    };
    return PmCard(
      padding: const EdgeInsets.all(10),
      color: [PmColors.mint, PmColors.warm, PmColors.sky][index],
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => id == null
            ? const ServicesScreen(standalone: true)
            : BookScreen(standalone: true, initialServiceId: id),
      )),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
              backgroundColor: Colors.white,
              foregroundColor: PmColors.forest,
              child: Icon(icon, size: 20)),
          const SizedBox(height: 7),
          Text(AppStrings.service(language, title),
              style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _requestTile(BuildContext context, String language, Map request) {
    final id = int.tryParse('${request['id']}');
    final status = AppStrings.status(language, '${request['status'] ?? 'new'}');
    final code = request['request_code']?.toString() ?? '';
    return PmCard(
      padding: const EdgeInsets.all(11),
      onTap: id == null
          ? null
          : () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => RequestDetailScreen(id: id)),
              ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: PmColors.mint,
            foregroundColor: PmColors.forest,
            child: Icon(Icons.list_alt_outlined, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    AppStrings.service(
                        language, '${request['service_title'] ?? ''}'),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(code.isEmpty ? status : '$code · $status',
                    style: const TextStyle(color: PmColors.muted)),
              ],
            ),
          ),
          if (id != null)
            const Icon(Icons.chevron_right, color: PmColors.forest),
        ],
      ),
    );
  }
}

class _DashboardWidth extends StatelessWidget {
  final EdgeInsets padding;
  final Widget child;
  const _DashboardWidth({required this.padding, required this.child});

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Padding(padding: padding, child: child),
        ),
      );
}

class _TileLayout extends StatelessWidget {
  final List<Widget> children;
  const _TileLayout({required this.children});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final largeText = MediaQuery.textScalerOf(context).scale(14) > 18;
          final stack = constraints.maxWidth < 270 || largeText;
          final width =
              stack ? constraints.maxWidth : (constraints.maxWidth - 16) / 3;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final child in children)
                SizedBox(width: width, child: child),
            ],
          );
        },
      );
}

class _Metric extends StatelessWidget {
  final String label;
  final Object? value;
  final Color color;
  const _Metric(
      {required this.label, required this.value, this.color = Colors.white});

  @override
  Widget build(BuildContext context) => PmCard(
        color: color,
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${value ?? 0}',
                style: Theme.of(context).textTheme.headlineSmall),
            Text(label,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

class _AiFeature extends StatelessWidget {
  final String title;
  final String description;
  final String action;
  final VoidCallback onTap;
  const _AiFeature({
    required this.title,
    required this.description,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(25),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(gradient: PmColors.feature),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final showArt = constraints.maxWidth >= 270 &&
                      MediaQuery.textScalerOf(context).scale(14) <= 18;
                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(color: PmColors.forest)),
                            const SizedBox(height: 7),
                            Text(description,
                                style: const TextStyle(color: PmColors.forest)),
                            const SizedBox(height: 10),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                  color: PmColors.forest,
                                  borderRadius: BorderRadius.circular(22)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 13, vertical: 10),
                                child: Text(action,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (showArt) ...[
                        const SizedBox(width: 6),
                        ExcludeSemantics(
                          child: Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: PmColors.muted)),
                            child: const Icon(Icons.auto_awesome_outlined,
                                size: 46, color: PmColors.forest),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
}
