import '../data/database/app_database.dart';
import 'package:sqflite/sqflite.dart';

class BusinessSettings {
  const BusinessSettings({
    required this.gstRegistered,
    required this.shopName,
    required this.ownerName,
    required this.phone,
    required this.address,
    required this.defaultDeliveryChargePaise,
    required this.gstNumber,
  });

  final String shopName;
  final String ownerName;
  final String phone;
  final String address;
  final bool gstRegistered;
  final String gstNumber;
  final int defaultDeliveryChargePaise;
}

class BusinessSettingsManager {
  static const String _shopNameKey = 'business.shop_name';
  static const String _ownerNameKey = 'business.owner_name';
  static const String _phoneKey = 'business.phone';
  static const String _addressKey = 'business.address';
  static const String _gstRegisteredKey = 'business.gst_registered';
  static const String _gstNumberKey = 'business.gst_number';
  static const String _deliveryChargeKey =
      'business.default_delivery_charge_paise';

  Future<BusinessSettings> load() async {
    final db = await AppDatabase.instance.database;
    final shopName = await _readValue(db, _shopNameKey);
    final ownerName = await _readValue(db, _ownerNameKey);
    final phone = await _readValue(db, _phoneKey);
    final address = await _readValue(db, _addressKey);
    final gstRaw = await _readValue(db, _gstRegisteredKey);
    final gstNumber = await _readValue(db, _gstNumberKey);
    final deliveryRaw = await _readValue(db, _deliveryChargeKey);

    final gstRegistered = gstRaw == null ? true : gstRaw == '1';
    final defaultDeliveryChargePaise = int.tryParse(deliveryRaw ?? '') ?? 0;

    return BusinessSettings(
      shopName: _fallback(shopName, 'My Flower Shop'),
      ownerName: _fallback(ownerName, ''),
      phone: _fallback(phone, ''),
      address: _fallback(address, ''),
      gstRegistered: gstRegistered,
      gstNumber: _fallback(gstNumber, ''),
      defaultDeliveryChargePaise: defaultDeliveryChargePaise,
    );
  }

  Future<void> setShopName(String value) async {
    final db = await AppDatabase.instance.database;
    await _writeValue(db, _shopNameKey, value.trim());
  }

  Future<void> setOwnerName(String value) async {
    final db = await AppDatabase.instance.database;
    await _writeValue(db, _ownerNameKey, value.trim());
  }

  Future<void> setPhone(String value) async {
    final db = await AppDatabase.instance.database;
    await _writeValue(db, _phoneKey, value.trim());
  }

  Future<void> setAddress(String value) async {
    final db = await AppDatabase.instance.database;
    await _writeValue(db, _addressKey, value.trim());
  }

  Future<void> setGstRegistered(bool value) async {
    final db = await AppDatabase.instance.database;
    await _writeValue(db, _gstRegisteredKey, value ? '1' : '0');
  }

  Future<void> setGstNumber(String value) async {
    final db = await AppDatabase.instance.database;
    await _writeValue(db, _gstNumberKey, value.trim());
  }

  Future<void> setDefaultDeliveryChargePaise(int paise) async {
    final db = await AppDatabase.instance.database;
    final normalized = paise < 0 ? 0 : paise;
    await _writeValue(db, _deliveryChargeKey, normalized.toString());
  }

  Future<String?> _readValue(Database db, String key) async {
    final rows = await db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> _writeValue(Database db, String key, String value) async {
    await db.insert(
      'settings',
      {
        'key': key,
        'value': value,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  String _fallback(String? value, String defaultValue) {
    if (value == null) return defaultValue;
    final trimmed = value.trim();
    return trimmed.isEmpty ? defaultValue : trimmed;
  }
}
