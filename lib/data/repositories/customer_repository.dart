import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/customer_profile_model.dart';
import '../models/delivery_address_model.dart';

class CustomerRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CustomerRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('No authenticated user.');
    }
    return uid;
  }

  DocumentReference<Map<String, dynamic>> get _doc =>
      _firestore.collection('users').doc(_uid);

  Stream<CustomerProfile?> watchProfile() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      return Stream<CustomerProfile?>.value(null);
    }
    return _firestore.collection('users').doc(uid).snapshots().map((snap) {
      final data = snap.data();
      if (!snap.exists || data == null) return null;
      return CustomerProfile.fromDoc(snap.id, data);
    });
  }

  Future<CustomerProfile?> fetchProfile() async {
    final snap = await _doc.get();
    final data = snap.data();
    if (!snap.exists || data == null) return null;
    return CustomerProfile.fromDoc(snap.id, data);
  }

  /// Creates users/{uid} only when missing. Never overwrites existing fields.
  Future<void> ensureProfileExists() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No authenticated user.');

    final ref = _firestore.collection('users').doc(user.uid);
    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (snap.exists) return;
      tx.set(ref, {
        'fullName': (user.displayName ?? '').trim(),
        'email': (user.email ?? '').trim(),
        'phoneNumber': null,
        'deliveryAddress': null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> updatePhoneNumber(String phoneNumber) async {
    final phone = phoneNumber.trim();
    await _ensureDocForPartialUpdate();
    await _doc.set({
      'phoneNumber': phone.isEmpty ? null : phone,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateDeliveryAddress(DeliveryAddressModel address) async {
    await _ensureDocForPartialUpdate();
    await _doc.set({
      'deliveryAddress': _addressToMap(address),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateProfileFields({String? fullName, String? email}) async {
    final data = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (fullName != null) data['fullName'] = fullName.trim();
    if (email != null) data['email'] = email.trim();
    if (data.length == 1) return;
    await _ensureDocForPartialUpdate();
    await _doc.set(data, SetOptions(merge: true));
  }

  Future<void> _ensureDocForPartialUpdate() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No authenticated user.');
    final ref = _firestore.collection('users').doc(user.uid);
    final snap = await ref.get();
    if (snap.exists) return;
    await ref.set({
      'fullName': (user.displayName ?? '').trim(),
      'email': (user.email ?? '').trim(),
      'phoneNumber': null,
      'deliveryAddress': null,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Map<String, dynamic> _addressToMap(DeliveryAddressModel a) {
    return {
      'fullAddress': a.fullAddress,
      'city': a.city,
      'area': a.area,
      // DeliveryAddressModel has no explicit street field; keep key for schema.
      'street': null,
      'building': a.building,
      'apartment': a.apartment,
      'floor': a.floor,
      'landmark': a.landmark,
      'latitude': a.latitude,
      'longitude': a.longitude,
      'deliveryInstructions': a.deliveryInstructions,
    };
  }
}
