import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_strings.dart';
import '../core/api_values.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';
import 'request_detail_screen.dart';
import 'customer_detail_screen.dart';

class BookScreen extends StatefulWidget {
  final bool standalone;
  final int? initialServiceId;
  final String? aiNote;
  const BookScreen(
      {super.key, this.standalone = false, this.initialServiceId, this.aiNote});
  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  Future<dynamic>? data;
  final form = GlobalKey<FormState>();
  int? serviceId, beneficiaryId;
  String priority = 'normal';
  final person = TextEditingController(),
      relationship = TextEditingController(),
      address = TextEditingController(),
      city = TextEditingController(text: 'Pune'),
      area = TextEditingController(),
      date = TextEditingController(),
      time = TextEditingController(),
      desc = TextEditingController(),
      special = TextEditingController();
  bool busy = false;
  String? error;
  @override
  void initState() {
    super.initState();
    serviceId = widget.initialServiceId;
    desc.text = widget.aiNote ?? '';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    data ??= Future.wait([
      context.read<SessionController>().api.get('/services'),
      context.read<SessionController>().api.get('/family')
    ]);
  }

  @override
  void dispose() {
    for (final c in [
      person,
      relationship,
      address,
      city,
      area,
      date,
      time,
      desc,
      special
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pickDate() async {
    final d = await showDatePicker(
        context: context,
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
        initialDate: DateTime.now());
    if (d != null && mounted) {
      date.text =
          '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> pickTime() async {
    final x =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (x != null && mounted) {
      time.text =
          '${x.hour.toString().padLeft(2, '0')}:${x.minute.toString().padLeft(2, '0')}';
    }
  }

  Future<void> review(List services) async {
    if (busy || !(form.currentState?.validate() ?? false) || serviceId == null) {
      return;
    }
    final language = context.read<SessionController>().language;
    String t(String key) => AppStrings.t(language, key);
    final service = services
        .whereType<Map>()
        .where((row) => apiId(row['id']) == serviceId)
        .firstOrNull;
    if (service == null) return;
    final confirmed = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (routeContext) => CustomerDetailScreen(
            title: t('reviewRequest'),
            heading: AppStrings.service(
                language, service['title']?.toString() ?? ''),
            icon: Icons.fact_check_outlined,
            subtitle: t('priceReview'),
            rows: [
              (t('person'), person.text),
              (
                t('address'),
                [address.text, area.text, city.text]
                    .where((x) => x.trim().isNotEmpty)
                    .join(', ')
              ),
              (t('date'), date.text),
              (t('time'), time.text),
              (t('description'), desc.text),
              (t('specialInstructions'), special.text),
            ],
            actionLabel: t('submit'),
            action: () => Navigator.pop(routeContext, true),
          ),
        ));
    if (confirmed == true && mounted) await submit();
  }

  Future<void> submit() async {
    if (busy || serviceId == null) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final s = context.read<SessionController>();
      final d = await s.api.post('/requests', body: {
        'service_id': serviceId,
        'beneficiary_id': beneficiaryId,
        'requested_for_name': person.text,
        'relationship': relationship.text,
        'address': address.text,
        'city': city.text,
        'area': area.text,
        'preferred_date': date.text,
        'preferred_time': time.text,
        'description': desc.text,
        'special_instructions': special.text,
        'priority': priority
      });
      final r = (d['request'] as Map).cast<String, dynamic>();
      if (!mounted) return;
      final id = int.tryParse('${r['id']}');
      if (id == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppStrings.t(s.language, 'successRequest'))),
        );
        return;
      }
      final route = MaterialPageRoute<void>(
        builder: (_) =>
            _BookingConfirmation(id: id, code: r['request_code']?.toString()),
      );
      if (widget.standalone) {
        Navigator.of(context).pushReplacement(route);
      } else {
        form.currentState?.reset();
        setState(() {
          serviceId = null;
          beneficiaryId = null;
          priority = 'normal';
          for (final field in [
            person,
            relationship,
            address,
            area,
            date,
            time,
            desc,
            special
          ]) {
            field.clear();
          }
          city.text = 'Pune';
        });
        Navigator.of(context).push(route);
      }
    } catch (e) {
      if (mounted) {
        setState(
            () => error = context.read<SessionController>().friendlyError(e));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SessionController>();
    String t(String k) => AppStrings.t(s.language, k);
    final body = FutureBuilder<dynamic>(
        future: data,
        builder: (c, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Padding(
                padding: const EdgeInsets.all(18),
                child: ErrorBox(snap.error.toString()));
          }
          final list = snap.data as List;
          final services = (((list[0] as Map)['services']) as List);
          final family = ((list[1] as Map)['people'] as List?) ?? [];
          return Form(
              key: form,
              child: ListView(padding: const EdgeInsets.all(18), children: [
                PmIntro(t('requestHelp'), subtitle: t('priceReview')),
                TextButton.icon(
                  onPressed: () => openCustomerWebsite(context, '/locations'),
                  icon: const Icon(Icons.location_on_outlined),
                  label: Text(t('checkCoverage')),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                    initialValue: services.any((entry) =>
                            entry is Map && apiId(entry['id']) == serviceId)
                        ? serviceId
                        : null,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: t('selectService')),
                    items: services.map<DropdownMenuItem<int>>((e) {
                      final x = (e as Map).cast<String, dynamic>();
                      return DropdownMenuItem(
                          value: apiId(x['id']),
                          child: Text(
                              AppStrings.service(s.language, x['title'] ?? ''),
                              overflow: TextOverflow.ellipsis));
                    }).toList(),
                    onChanged: (v) => setState(() => serviceId = v),
                    validator: (v) => v == null ? t('selectService') : null),
                const SizedBox(height: 12),
                DropdownButtonFormField<int?>(
                    initialValue: beneficiaryId,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: t('familyMember')),
                    items: [
                      DropdownMenuItem<int?>(
                          value: null, child: Text(t('enterManually'))),
                      ...family.map<DropdownMenuItem<int?>>((e) {
                        final x = (e as Map).cast<String, dynamic>();
                        return DropdownMenuItem(
                            value: apiId(x['id']),
                            child: Text(
                                '${x['name']} · ${x['relationship'] ?? ''}'));
                      })
                    ],
                    onChanged: (v) {
                      setState(() => beneficiaryId = v);
                      if (v != null) {
                        final x = (family.firstWhere((e) => apiId(e['id']) == v)
                            as Map);
                        person.text = x['name']?.toString() ?? '';
                        relationship.text = x['relationship']?.toString() ?? '';
                        if (address.text.isEmpty) {
                          address.text = x['address']?.toString() ?? '';
                        }
                        if (area.text.isEmpty) {
                          area.text = x['area']?.toString() ?? '';
                        }
                      }
                    }),
                const SizedBox(height: 12),
                TextFormField(
                    controller: person,
                    decoration: InputDecoration(labelText: t('person'))),
                const SizedBox(height: 12),
                TextFormField(
                    controller: relationship,
                    decoration: InputDecoration(labelText: t('relationship'))),
                const SizedBox(height: 12),
                TextFormField(
                    controller: address,
                    maxLines: 2,
                    decoration: InputDecoration(labelText: t('address')),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? t('address') : null),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                      child: TextFormField(
                          controller: city,
                          decoration: InputDecoration(labelText: t('city')))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: TextFormField(
                          controller: area,
                          decoration: InputDecoration(labelText: t('area'))))
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                      child: TextFormField(
                          controller: date,
                          readOnly: true,
                          onTap: pickDate,
                          decoration: InputDecoration(
                              labelText: t('date'),
                              suffixIcon: const Icon(Icons.calendar_today)))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: TextFormField(
                          controller: time,
                          readOnly: true,
                          onTap: pickTime,
                          decoration: InputDecoration(
                              labelText: t('time'),
                              suffixIcon: const Icon(Icons.schedule))))
                ]),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                    initialValue: priority,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: t('priority')),
                    items: [
                      DropdownMenuItem(
                          value: 'normal', child: Text(t('normal'))),
                      DropdownMenuItem(value: 'high', child: Text(t('high'))),
                      DropdownMenuItem(
                          value: 'urgent', child: Text(t('urgent')))
                    ],
                    onChanged: (v) => setState(() => priority = v ?? 'normal')),
                const SizedBox(height: 12),
                TextFormField(
                    controller: desc,
                    minLines: 4,
                    maxLines: 7,
                    decoration: InputDecoration(labelText: t('description')),
                    validator: (v) =>
                        (v ?? '').trim().length < 5 ? t('description') : null),
                const SizedBox(height: 12),
                TextFormField(
                    controller: special,
                    minLines: 2,
                    maxLines: 4,
                    decoration:
                        InputDecoration(labelText: t('specialInstructions'))),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  ErrorBox(error!)
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                    onPressed: busy ? null : () => review(services),
                    icon: busy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.check_circle_outline),
                    label: Text(t('reviewRequest'))),
                const SizedBox(height: 10),
                Text(t('emergency'),
                    textAlign: TextAlign.center,
                    style: Theme.of(c).textTheme.bodySmall)
              ]));
        });
    return Scaffold(appBar: AppBar(title: Text(t('book'))), body: body);
  }
}

class _BookingConfirmation extends StatelessWidget {
  final int id;
  final String? code;
  const _BookingConfirmation({required this.id, this.code});

  @override
  Widget build(BuildContext context) {
    final language = context.watch<SessionController>().language;
    String t(String key) => AppStrings.t(language, key);
    return Scaffold(
      appBar: AppBar(title: Text(t('book'))),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          PmIntro(
            t('successRequest'),
            subtitle: t('priceReview'),
            color: PmColors.lime,
            icon: Icons.check_circle_outline,
          ),
          if (code != null && code!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            PmCard(child: Text(code!)),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => RequestDetailScreen(id: id)),
            ),
            icon: const Icon(Icons.arrow_forward),
            label: Text(t('viewDetails')),
          ),
        ],
      ),
    );
  }
}
