import 'package:flutter/foundation.dart';
import '../models/address_model.dart';

class AddressProvider extends ChangeNotifier {
  final List<AddressModel> _addresses = [];

  List<AddressModel> get addresses => List.unmodifiable(_addresses);

  AddressModel? get defaultAddress {
    try {
      return _addresses.firstWhere((a) => a.isDefault);
    } catch (_) {
      return _addresses.isNotEmpty ? _addresses.first : null;
    }
  }

  void addAddress(AddressModel address) {
    // If this is the first address, make it default automatically
    final isFirst = _addresses.isEmpty;
    _addresses.add(
      isFirst ? address.copyWith(isDefault: true) : address,
    );
    notifyListeners();
  }

  void updateAddress(AddressModel updated) {
    final idx = _addresses.indexWhere((a) => a.id == updated.id);
    if (idx == -1) return;
    _addresses[idx] = updated;
    notifyListeners();
  }

  void deleteAddress(String id) {
    final wasDefault = _addresses.any((a) => a.id == id && a.isDefault);
    _addresses.removeWhere((a) => a.id == id);
    // Promote first remaining address to default if needed
    if (wasDefault && _addresses.isNotEmpty) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }
    notifyListeners();
  }

  void setDefault(String id) {
    for (int i = 0; i < _addresses.length; i++) {
      _addresses[i] = _addresses[i].copyWith(isDefault: _addresses[i].id == id);
    }
    notifyListeners();
  }
}
