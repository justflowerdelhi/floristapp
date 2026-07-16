import 'package:flutter/foundation.dart';
import '../data/repositories/purchase_repository.dart';
import '../managers/purchase_manager.dart';

class PurchaseProvider extends ChangeNotifier {
  PurchaseProvider(this._purchaseManager);

  final PurchaseManager _purchaseManager;

  List<PurchaseListItem> _items = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _filterStatus = 'all'; // 'all', 'pending', 'purchased'
  String _filterCategory = 'all';

  List<PurchaseListItem> get items => _filteredItems;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get pendingCount => _items.where((i) => !i.purchased).length;
  int get purchasedCount => _items.where((i) => i.purchased).length;
  String get filterStatus => _filterStatus;
  String get filterCategory => _filterCategory;

  List<PurchaseListItem> get _filteredItems {
    var filtered = _items;

    // Apply search
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((item) {
        final name = item.productName.toLowerCase();
        final category = item.productCategory.toLowerCase();
        return name.contains(_searchQuery.toLowerCase()) ||
            category.contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Apply status filter
    if (_filterStatus == 'pending') {
      filtered = filtered.where((i) => !i.purchased).toList();
    } else if (_filterStatus == 'purchased') {
      filtered = filtered.where((i) => i.purchased).toList();
    }

    // Apply category filter
    if (_filterCategory != 'all') {
      filtered = filtered.where((i) => i.productCategory == _filterCategory).toList();
    }

    return filtered;
  }

  Map<String, List<PurchaseListItem>> get groupedItems {
    final grouped = <String, List<PurchaseListItem>>{};
    for (final item in _filteredItems) {
      grouped.putIfAbsent(item.productCategory, () => []).add(item);
    }
    return grouped;
  }

  List<String> get categories {
    final cats = _items.map((i) => i.productCategory).toSet().toList();
    cats.sort();
    return cats;
  }

  Future<void> loadItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _purchaseManager.getTodayList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(String value) {
    _filterStatus = value;
    notifyListeners();
  }

  void setCategoryFilter(String value) {
    _filterCategory = value;
    notifyListeners();
  }

  void clearFilters() {
    _filterStatus = 'all';
    _filterCategory = 'all';
    _searchQuery = '';
    notifyListeners();
  }

  Future<bool> addItem({
    required int productId,
    required int quantity,
    required String unit,
    String? supplier,
    String priority = 'Normal',
    String? remarks,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _purchaseManager.addItem(
        productId: productId,
        quantity: quantity,
        unit: unit,
        supplier: supplier,
        priority: priority,
        remarks: remarks,
      );
      
      await loadItems();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateItem({
    required int id,
    int? quantity,
    String? unit,
    String? supplier,
    String? priority,
    String? remarks,
    bool? purchased,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _purchaseManager.updateItem(
        id: id,
        quantity: quantity,
        unit: unit,
        supplier: supplier,
        priority: priority,
        remarks: remarks,
        purchased: purchased,
      );
      
      await loadItems();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteItem(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _purchaseManager.deleteItem(id);
      
      _items.removeWhere((i) => i.id == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> togglePurchased(int id) async {
    final item = _items.firstWhere((i) => i.id == id);
    final newPurchased = !item.purchased;
    
    return updateItem(id: id, purchased: newPurchased);
  }

  Future<bool> clearPurchased() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _purchaseManager.clearAllPurchased();
      
      await loadItems();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getInventoryTrackedProducts() async {
    return _purchaseManager.getInventoryTrackedProducts();
  }

  Future<List<Map<String, dynamic>>> getLowStockProducts() async {
    return _purchaseManager.getLowStockProducts();
  }

  Future<bool> generateAutoSuggestedItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _purchaseManager.generateAutoSuggestedItems();
      
      await loadItems();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  String generateWhatsAppText(String shopName) {
    final buffer = StringBuffer();
    buffer.writeln('🌸 $shopName');
    buffer.writeln("TODAY'S MARKET LIST");
    buffer.writeln();

    final grouped = groupedItems;
    for (final category in grouped.keys) {
      buffer.writeln(category);
      for (final item in grouped[category]!) {
        buffer.writeln('${_getCategoryEmoji(category)} ${item.productName}');
        buffer.writeln('${item.quantity} ${item.unit}');
        buffer.writeln();
      }
    }

    return buffer.toString();
  }

  String _getCategoryEmoji(String category) {
    switch (category.toLowerCase()) {
      case 'flowers':
        return '🌹';
      case 'fillers':
        return '🌿';
      case 'foliage':
        return '🍃';
      case 'packing':
        return '🎀';
      case 'accessories':
        return '✨';
      default:
        return '📦';
    }
  }

  Future<void> refresh() async {
    await loadItems();
  }
}
