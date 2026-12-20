import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';

class FamilyEntryScreen extends StatefulWidget {
  const FamilyEntryScreen({super.key, required this.property});
  final bool property;

  @override
  State<FamilyEntryScreen> createState() => _FamilyEntryScreenState();
}

class _FamilyEntryScreenState extends State<FamilyEntryScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _details = TextEditingController();
  final _area = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _details.dispose();
    _area.dispose();
    super.dispose();
  }

  Future<void> _save(SessionController session) async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await session.api.post(
        widget.property ? '/family/properties' : '/family/beneficiaries',
        body: widget.property
            ? {
                'property_name': _name.text.trim(),
                'address': _details.text.trim()
              }
            : {
                'name': _name.text.trim(),
                'relationship': _details.text.trim(),
                'area': _area.text.trim(),
                'city': 'Pune'
              },
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) setState(() => _error = session.friendlyError(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    String t(String key) => AppStrings.t(session.language, key);
    final title = t(widget.property ? 'addProperty' : 'addFamilyMember');
    String? requiredField(String? value) =>
        value == null || value.trim().isEmpty ? t('requiredField') : null;

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              PmIntro(title,
                  color: widget.property ? PmColors.sky : PmColors.mint,
                  icon: widget.property
                      ? Icons.house_outlined
                      : Icons.group_add_outlined),
              const SizedBox(height: 14),
              PmCard(
                child: Column(children: [
                  TextFormField(
                      controller: _name,
                      enabled: !_saving,
                      validator: requiredField,
                      decoration: InputDecoration(
                          labelText:
                              t(widget.property ? 'propertyName' : 'name'))),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _details,
                      enabled: !_saving,
                      validator: widget.property ? requiredField : null,
                      maxLines: widget.property ? 3 : 1,
                      decoration: InputDecoration(
                          labelText:
                              t(widget.property ? 'address' : 'relationship'))),
                  if (!widget.property) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                        controller: _area,
                        enabled: !_saving,
                        decoration: InputDecoration(labelText: t('area'))),
                  ],
                ]),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                ErrorBox(_error!)
              ],
              const SizedBox(height: 16),
              FilledButton(
                  onPressed: _saving ? null : () => _save(session),
                  child: Text(t(_saving ? 'loading' : 'save'))),
              const SizedBox(height: 8),
              OutlinedButton(
                  onPressed: _saving ? null : () => Navigator.pop(context),
                  child: Text(t('cancel'))),
            ],
          ),
        ),
      ),
    );
  }
}
