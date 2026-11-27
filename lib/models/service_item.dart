import 'package:cloud_firestore/cloud_firestore.dart';

/// One service listed in ServiceNest.
class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.ownerId,
  });

  final String id;
  final String title;
  final String description;

  /// Name of a supported icon, such as 'build' or 'cleaning_services'.
  final String icon;

  /// The user who created the service.
  final String? ownerId;

  factory ServiceItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ServiceItem(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      icon: data['icon'] as String? ?? 'build',
      ownerId: data['ownerId'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'icon': icon,
    'ownerId': ownerId,
  };
}
