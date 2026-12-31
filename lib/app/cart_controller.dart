import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/cart_rules.dart';

/// The student's booking basket (F10). Kept on the device, per account, until
/// the booking is confirmed; nothing is written to Firestore before that.
class CartController extends ChangeNotifier {
  String? _uid;
  List<CartItem> _items = const [];

  List<CartItem> get items => _items;
  int get count => _items.length;
  bool get isFull => _items.length >= CartRules.maxItems;

  static String _key(String uid) => 'cart_v1_$uid';

  /// Loads the basket of [uid] (the account that just signed in).
  Future<void> attach(String uid) async {
    if (_uid == uid) return;
    _uid = uid;
    _items = const [];
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_uid != uid) return;
      final raw = prefs.getString(_key(uid));
      final list = raw == null ? const [] : jsonDecode(raw) as List;
      _items = [
        for (final e in list)
          if (CartItem.fromJson(e) != null) CartItem.fromJson(e)!,
      ].take(CartRules.maxItems).toList();
    } catch (_) {
      _items = const [];
    }
    notifyListeners();
  }

  /// Signing out: the next account must not see this basket. What is stored
  /// stays for the owner's next sign in.
  void detach() {
    _uid = null;
    _items = const [];
    notifyListeners();
  }

  /// Adds a device. False when the basket already holds the maximum.
  Future<bool> add(CartItem item) async {
    if (isFull) return false;
    _items = [..._items, item];
    notifyListeners();
    await _save();
    return true;
  }

  Future<void> removeAt(int index) async {
    if (index < 0 || index >= _items.length) return;
    _items = [..._items]..removeAt(index);
    notifyListeners();
    await _save();
  }

  /// After a confirmed booking, or on request.
  Future<void> clear() async {
    _items = const [];
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_items.isEmpty) {
        await prefs.remove(_key(uid));
      } else {
        await prefs.setString(
            _key(uid), jsonEncode(_items.map((e) => e.toJson()).toList()));
      }
    } catch (_) {
      // The basket still works in memory.
    }
  }
}
