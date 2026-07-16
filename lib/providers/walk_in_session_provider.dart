import 'package:flutter/foundation.dart';

import '../models/walk_in_enums.dart';
import '../models/walk_in_line_item.dart';
import '../models/walk_in_session.dart';
import '../managers/walk_in_manager.dart';

class WalkInSessionProvider extends ChangeNotifier {
  WalkInSessionProvider(this._walkInManager);

  final WalkInManager _walkInManager;

  WalkInSession _session = WalkInSession.empty(FulfilmentType.takeAway);
  bool _isBusy = false;
  String? _error;

  WalkInSession get session => _session;
  bool get isBusy => _isBusy;
  String? get error => _error;

  int get grandTotalPaise => _walkInManager.currentGrandTotal(_session);

  Future<void> initialize(FulfilmentType type) async {
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      _session = await _walkInManager.startOrResume(type);
    } catch (e) {
      _error = e.toString();
      _session = WalkInSession.empty(type);
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> initializeWithCustomer(
    FulfilmentType type, {
    required int customerId,
    required String customerName,
    required String customerPhone,
    String recipientName = '',
    String occasion = '',
  }) async {
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      _session = await _walkInManager.startOrResume(type);
      _session = _session.copyWith(
        customerPhone: customerPhone,
        customerName: customerName,
        recipientName: recipientName,
        occasion: occasion,
      );
    } catch (e) {
      _error = e.toString();
      _session = WalkInSession.empty(type);
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void patchSession(WalkInSession next) {
    _session = next;
    notifyListeners();
  }

  void setLines(List<WalkInLineItem> lines) {
    _session = _walkInManager.withLines(_session, lines);
    notifyListeners();
  }

  Future<String?> lookupCustomerName(String phone) async {
    try {
      return await _walkInManager.lookupCustomerName(phone);
    } catch (_) {
      return null;
    }
  }

  void setSinglePayment(PaymentMethod method) {
    final total = _walkInManager.currentGrandTotal(_session);
    _session = _walkInManager.withSinglePayment(_session, method, total);
    notifyListeners();
  }

  Future<void> saveDraft() async {
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _walkInManager.saveDraft(_session);
      _session = result.session;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<int?> confirmOrder() async {
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _walkInManager.confirmOrder(_session);
      _session = WalkInSession.empty(_session.fulfilmentType);
      return result.orderId;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
