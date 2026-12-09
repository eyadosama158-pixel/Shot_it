import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/delivery_address_model.dart';
import '../../../data/repositories/customer_repository.dart';
import 'customer_state.dart';

class CustomerCubit extends Cubit<CustomerState> {
  final CustomerRepository _repository;
  StreamSubscription? _sub;

  CustomerCubit(this._repository) : super(const CustomerState());

  Future<void> start() async {
    emit(state.copyWith(status: CustomerStatus.loading, clearMessage: true));
    await _sub?.cancel();
    _sub = _repository.watchProfile().listen(
      (profile) {
        emit(
          state.copyWith(
            status: CustomerStatus.ready,
            profile: profile,
            clearMessage: true,
          ),
        );
      },
      onError: (e) {
        emit(
          state.copyWith(
            status: CustomerStatus.failure,
            message: 'Unable to load profile.',
          ),
        );
      },
    );

    try {
      await _repository.ensureProfileExists();
    } catch (_) {
      // Profile creation may fail if rules are not deployed yet; snapshot may still work.
      if (state.profile == null) {
        emit(
          state.copyWith(
            status: CustomerStatus.failure,
            message: 'Profile could not be initialized. Check Firestore rules/connection.',
          ),
        );
      }
    }
  }

  Future<bool> savePhoneNumber(String phone) async {
    emit(state.copyWith(savingPhone: true, clearMessage: true));
    try {
      await _repository.updatePhoneNumber(phone);
      emit(state.copyWith(savingPhone: false));
      return true;
    } catch (e) {
      emit(
        state.copyWith(
          savingPhone: false,
          message: 'Failed to save phone number.',
        ),
      );
      return false;
    }
  }

  Future<bool> saveDeliveryAddress(DeliveryAddressModel address) async {
    emit(state.copyWith(savingAddress: true, clearMessage: true));
    try {
      await _repository.updateDeliveryAddress(address);
      emit(state.copyWith(savingAddress: false));
      return true;
    } catch (e) {
      emit(
        state.copyWith(
          savingAddress: false,
          message: 'Failed to save delivery address.',
        ),
      );
      return false;
    }
  }

  Future<void> refresh() async {
    try {
      final profile = await _repository.fetchProfile();
      emit(state.copyWith(status: CustomerStatus.ready, profile: profile));
    } catch (_) {}
  }

  Future<void> syncIdentity({String? fullName, String? email}) async {
    try {
      await _repository.updateProfileFields(fullName: fullName, email: email);
    } catch (_) {
      // Non-fatal: Firestore profile can be synced later.
    }
  }

  Future<void> clearForSignOut() async {
    await _sub?.cancel();
    _sub = null;
    emit(const CustomerState());
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
