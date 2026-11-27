import 'package:flutter/material.dart';
import 'package:servicenest/models/service_item.dart';
import 'package:servicenest/services/auth_service.dart';
import 'package:servicenest/services/service_repository.dart';
import 'package:servicenest/widgets/service_form.dart';

class ServicePage extends StatefulWidget {
  const ServicePage({super.key});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  final _repo = ServiceRepository();
  final _auth = AuthService();

  String get _uid => _auth.currentUser?.uid ?? '';

  void _snack(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : null,
      ),
    );
  }

  // CREATE
  Future<void> _createService() async {
    final result = await showDialog<ServiceFormResult>(
      context: context,
      builder: (_) => const ServiceForm(),
    );
    if (result == null) {
      return;
    }
    try {
      await _repo.create(
        title: result.title,
        description: result.description,
        icon: result.icon,
        ownerId: _uid,
      );
      if (mounted) {
        _snack('Service added');
      }
    } catch (_) {
      if (mounted) {
        _snack('Could not add service. Please try again.', error: true);
      }
    }
  }

  // UPDATE
  Future<void> _editService(ServiceItem item) async {
    final result = await showDialog<ServiceFormResult>(
      context: context,
      builder: (_) => ServiceForm(
        initialTitle: item.title,
        initialDescription: item.description,
        initialIcon: item.icon,
      ),
    );
    if (result == null) {
      return;
    }
    try {
      await _repo.update(
        item.id,
        title: result.title,
        description: result.description,
        icon: result.icon,
      );
      if (mounted) {
        _snack('Service updated');
      }
    } catch (_) {
      if (mounted) {
        _snack('Could not update service. Please try again.', error: true);
      }
    }
  }

  // DELETE (with confirmation)
  Future<void> _deleteService(ServiceItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete service?'),
        content: Text('"${item.title}" will be removed permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    try {
      await _repo.delete(item.id);
      if (mounted) {
        _snack('Service deleted');
      }
    } catch (_) {
      if (mounted) {
        _snack('Could not delete service. Please try again.', error: true);
      }
    }
  }

  // LOGOUT
  Future<void> _signOut() async {
    await _auth.logout();
    // main.dart's auth listener returns the user to the Home page.
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Services'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: _signOut,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createService,
        icon: const Icon(Icons.add),
        label: const Text('Add service'),
      ),
      body: StreamBuilder<List<ServiceItem>>(
        stream: _repo.watchServices(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load services.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.design_services, size: 64, color: colors.primary),
                  const SizedBox(height: 12),
                  Text('No services yet', style: text.titleMedium),
                  const SizedBox(height: 4),
                  const Text('Tap "Add service" to create one.'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                  leading: CircleAvatar(
                    backgroundColor: colors.secondary,
                    child: Icon(iconFor(item.icon), color: colors.onSecondary),
                  ),
                  title: Text(item.title, style: text.titleMedium),
                  subtitle: Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _editService(item);
                      } else if (value == 'delete') {
                        _deleteService(item);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
