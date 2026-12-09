import 'package:firebase_auth/firebase_auth.dart';

import '../local/hive_order_cart_local_data_source.dart';
import '../../logic/cubits/cart/cart_cubit.dart';

class CartRepository {
  final CartLocalDataSource _local;
  final FirebaseAuth _auth;

  CartRepository(this._local, {FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  Future<List<CartItem>> loadForCurrentUser() async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return const [];
    return _local.load(uid);
  }

  Future<void> saveForCurrentUser(List<CartItem> items) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;
    await _local.save(uid, items);
  }

  Future<void> clearForCurrentUser() async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;
    await _local.clear(uid);
  }
}
