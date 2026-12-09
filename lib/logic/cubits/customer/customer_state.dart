import '../../../data/models/customer_profile_model.dart';

enum CustomerStatus { initial, loading, ready, failure }

class CustomerState {
  final CustomerStatus status;
  final CustomerProfile? profile;
  final String? message;
  final bool savingPhone;
  final bool savingAddress;

  const CustomerState({
    this.status = CustomerStatus.initial,
    this.profile,
    this.message,
    this.savingPhone = false,
    this.savingAddress = false,
  });

  CustomerState copyWith({
    CustomerStatus? status,
    CustomerProfile? profile,
    String? message,
    bool? savingPhone,
    bool? savingAddress,
    bool clearMessage = false,
    bool clearProfile = false,
  }) {
    return CustomerState(
      status: status ?? this.status,
      profile: clearProfile ? null : (profile ?? this.profile),
      message: clearMessage ? null : (message ?? this.message),
      savingPhone: savingPhone ?? this.savingPhone,
      savingAddress: savingAddress ?? this.savingAddress,
    );
  }
}
