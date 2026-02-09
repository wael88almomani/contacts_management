import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contact.dart';
import '../utils/constants.dart';

class ContactService {
  final CollectionReference<Map<String, dynamic>> _collection =
      FirebaseFirestore.instance.collection(AppConstants.contactsCollection);

  Stream<List<Contact>> watchContacts() {
    return _collection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(Contact.fromSnapshot)
              .where((contact) => contact.name.trim().isNotEmpty)
              .toList(),
        );
  }

  Future<void> addContact({
    required String name,
    required String phone,
    required String email,
    required ContactType type,
  }) {
    final Contact contact = Contact(
      id: '',
      name: name,
      phone: phone,
      email: email,
      type: type,
      createdAt: DateTime.now(),
    );
    return _collection.add(contact.toMap());
  }

  Future<void> updateContact({
    required String id,
    required String name,
    required String phone,
    required String email,
    required ContactType type,
  }) {
    return _collection.doc(id).update({
      'name': name,
      'phone': phone,
      'email': email,
      'type': type.label,
    });
  }

  Future<void> deleteContact(String id) {
    return _collection.doc(id).delete();
  }

  Future<void> refresh() async {
    await _collection.limit(1).get();
  }
}
