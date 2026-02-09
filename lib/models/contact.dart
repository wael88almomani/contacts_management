import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum ContactType { personal, work }

extension ContactTypeX on ContactType {
  String get label {
    switch (this) {
      case ContactType.personal:
        return 'Personal';
      case ContactType.work:
        return 'Work';
    }
  }

  IconData get icon {
    switch (this) {
      case ContactType.personal:
        return Icons.person;
      case ContactType.work:
        return Icons.business_center;
    }
  }

  Color chipColor(ColorScheme scheme) {
    switch (this) {
      case ContactType.personal:
        return scheme.primary.withValues(alpha: 0.12);
      case ContactType.work:
        return scheme.secondary.withValues(alpha: 0.12);
    }
  }

  Color chipTextColor(ColorScheme scheme) {
    switch (this) {
      case ContactType.personal:
        return scheme.primary;
      case ContactType.work:
        return scheme.secondary;
    }
  }
}

class Contact {
  final String id;
  final String name;
  final String phone;
  final String email;
  final ContactType type;
  final DateTime createdAt;

  const Contact({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.type,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'type': type.label,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  static Contact fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) {
      return Contact(
        id: snapshot.id,
        name: '',
        phone: '',
        email: '',
        type: ContactType.personal,
        createdAt: DateTime.now(),
      );
    }

    final String typeValue = (data['type'] as String?) ?? 'Personal';
    final String normalized = typeValue.trim().toLowerCase();
    return Contact(
      id: snapshot.id,
      name: (data['name'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      type: ContactType.values.firstWhere(
        (value) =>
            value.name == normalized || value.label.toLowerCase() == normalized,
        orElse: () => ContactType.personal,
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
