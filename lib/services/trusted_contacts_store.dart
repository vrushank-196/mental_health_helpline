import 'dart:convert';

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/trusted_contact.dart';

/// Holds the user's trusted contacts (at most [maxContacts]) and saves them
/// only on this phone using shared_preferences. Nothing leaves the device.
class TrustedContactsStore extends ChangeNotifier {
  TrustedContactsStore(this._prefs);

  /// Key under which the list is stored on the phone.
  static const String storageKey = 'trusted_contacts_v1';

  /// The brief asks for at most 3 trusted contacts.
  static const int maxContacts = 3;

  final SharedPreferences _prefs;
  List<TrustedContact> _contacts = <TrustedContact>[];

  /// The saved contacts, in the order they were added. Read-only.
  List<TrustedContact> get contacts =>
      List<TrustedContact>.unmodifiable(_contacts);

  /// True while there is room for another contact.
  bool get canAddMore => _contacts.length < maxContacts;

  /// Reads saved contacts from the phone. Call once at app startup.
  void load() {
    final String? raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      _contacts = <TrustedContact>[];
      notifyListeners();
      return;
    }

    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      _contacts = decoded
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> json) =>
                TrustedContact.fromJson(json.cast<String, Object?>()),
          )
          .take(maxContacts)
          .toList();
    } catch (_) {
      // Saved data is unreadable: start clean instead of crashing.
      _contacts = <TrustedContact>[];
    }
    notifyListeners();
  }

  /// Adds a contact. Returns false when the list is already full.
  Future<bool> add({required String name, required String phone}) async {
    if (!canAddMore) {
      return false;
    }

    final TrustedContact contact = TrustedContact(
      id: _newId(),
      name: name.trim(),
      phone: cleanPhoneNumber(phone),
    );
    _contacts = <TrustedContact>[..._contacts, contact];
    notifyListeners();
    await _save();
    return true;
  }

  /// Replaces the saved contact that has the same id.
  /// Returns false when no contact with that id exists.
  Future<bool> update(TrustedContact updated) async {
    final int index = _contacts.indexWhere(
      (TrustedContact contact) => contact.id == updated.id,
    );
    if (index == -1) {
      return false;
    }

    final List<TrustedContact> next = List<TrustedContact>.of(_contacts);
    next[index] = TrustedContact(
      id: updated.id,
      name: updated.name.trim(),
      phone: cleanPhoneNumber(updated.phone),
    );
    _contacts = next;
    notifyListeners();
    await _save();
    return true;
  }

  /// Deletes the contact with [id], if it exists.
  Future<void> remove(String id) async {
    _contacts = _contacts
        .where((TrustedContact contact) => contact.id != id)
        .toList();
    notifyListeners();
    await _save();
  }

  String _newId() {
    String id = DateTime.now().microsecondsSinceEpoch.toString();
    int suffix = 0;
    while (_contacts.any((TrustedContact contact) => contact.id == id)) {
      suffix++;
      id = '${DateTime.now().microsecondsSinceEpoch}-$suffix';
    }
    return id;
  }

  Future<void> _save() async {
    final String encoded = jsonEncode(
      _contacts.map((TrustedContact contact) => contact.toJson()).toList(),
    );
    await _prefs.setString(storageKey, encoded);
  }
}
