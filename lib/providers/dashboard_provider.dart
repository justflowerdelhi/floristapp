import 'package:flutter/foundation.dart';
import '../managers/dashboard_manager.dart';
import '../models/dashboard_summary.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider(this._dashboardManager);

  final DashboardManager _dashboardManager;

  DashboardSummary _summary = DashboardSummary.empty();
  bool _isLoading = false;
  String? _error;

  DashboardSummary get summary => _summary;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSummary() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _summary = await _dashboardManager.getTodaySummary();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadSummary();
  }
}
