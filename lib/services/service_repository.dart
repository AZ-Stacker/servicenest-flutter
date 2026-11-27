import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:servicenest/models/service_item.dart';

/// All Firestore reads and writes for service items.
class ServiceRepository {
  ServiceRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _services =>
      _db.collection('services');

  /// Live stream of all services, newest first.
  Stream<List<ServiceItem>> watchServices() {
    return _services
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ServiceItem.fromDoc).toList());
  }

  /// Create: adds a new service and returns its id.
  Future<String> create({
    required String title,
    required String description,
    required String icon,
    required String ownerId,
  }) async {
    final ref = await _services.add({
      'title': title.trim(),
      'description': description.trim(),
      'icon': icon,
      'ownerId': ownerId,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// Update: changes the title, description and icon of an existing service.
  Future<void> update(
    String id, {
    required String title,
    required String description,
    required String icon,
  }) {
    return _services.doc(id).update({
      'title': title.trim(),
      'description': description.trim(),
      'icon': icon,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete: removes a service. Confirmation happens in the UI.
  Future<void> delete(String id) => _services.doc(id).delete();
}
