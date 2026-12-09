import 'delivery_address_model.dart';

class CustomerProfile {
  final String uid;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final DeliveryAddressModel? deliveryAddress;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CustomerProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.deliveryAddress,
    this.createdAt,
    this.updatedAt,
  });

  bool get hasPhoneNumber =>
      phoneNumber != null && phoneNumber!.trim().isNotEmpty;
  bool get hasDeliveryAddress =>
      deliveryAddress != null && deliveryAddress!.fullAddress.trim().isNotEmpty;

  CustomerProfile copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? phoneNumber,
    DeliveryAddressModel? deliveryAddress,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearPhoneNumber = false,
    bool clearDeliveryAddress = false,
  }) {
    return CustomerProfile(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: clearPhoneNumber ? null : (phoneNumber ?? this.phoneNumber),
      deliveryAddress: clearDeliveryAddress
          ? null
          : (deliveryAddress ?? this.deliveryAddress),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'deliveryAddress': deliveryAddress?.toJson(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory CustomerProfile.fromDoc(String uid, Map<String, dynamic> data) {
    final addressRaw = data['deliveryAddress'];
    DeliveryAddressModel? address;
    if (addressRaw is Map) {
      address = DeliveryAddressModel.fromJson(
        Map<String, dynamic>.from(addressRaw),
      );
    }

    return CustomerProfile(
      uid: uid,
      fullName: _str(data['fullName']),
      email: _str(data['email']),
      phoneNumber: _nullableStr(data['phoneNumber']),
      deliveryAddress: address,
      createdAt: _toDate(data['createdAt']),
      updatedAt: _toDate(data['updatedAt']),
    );
  }

  static String _str(dynamic value) => (value ?? '').toString().trim();

  static String? _nullableStr(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    try {
      // Firestore Timestamp has toDate(); keep dynamic to avoid tight coupling here.
      final dynamic v = value;
      final DateTime dt = v.toDate() as DateTime;
      return dt;
    } catch (_) {
      return null;
    }
  }
}
