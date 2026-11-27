import 'package:flutter/material.dart';

/// Icon names stored in Firestore, mapped to Material icons.
const Map<String, IconData> serviceIcons = {
  'build': Icons.build,
  'cleaning_services': Icons.cleaning_services,
  'plumbing': Icons.plumbing,
  'electrical_services': Icons.electrical_services,
  'handyman': Icons.handyman,
  'local_shipping': Icons.local_shipping,
  'pest_control': Icons.pest_control,
  'yard': Icons.yard,
};

IconData iconFor(String name) => serviceIcons[name] ?? Icons.build_circle;

/// Returned by [ServiceForm] when the user taps Save.
class ServiceFormResult {
  const ServiceFormResult({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final String icon;
}

/// Dialog form used for both Create and Update.
class ServiceForm extends StatefulWidget {
  const ServiceForm({
    super.key,
    this.initialTitle = '',
    this.initialDescription = '',
    this.initialIcon = 'build',
  });

  final String initialTitle;
  final String initialDescription;
  final String initialIcon;

  @override
  State<ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<ServiceForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late String _icon;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.initialTitle);
    _description = TextEditingController(text: widget.initialDescription);
    _icon = widget.initialIcon;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.pop(
      context,
      ServiceFormResult(
        title: _title.text,
        description: _description.text,
        icon: _icon,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialTitle.isNotEmpty;

    return AlertDialog(
      title: Text(isEditing ? 'Edit service' : 'New service'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Service title'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a title'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a description'
                    : null,
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Icon',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in serviceIcons.entries)
                    ChoiceChip(
                      avatar: Icon(entry.value, size: 18),
                      label: const SizedBox.shrink(),
                      selected: _icon == entry.key,
                      onSelected: (_) => setState(() => _icon = entry.key),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
