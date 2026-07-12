import '../database/app_database.dart';

class CustomerRecord {
  final int id;
  final String phone;
  final String name;
  final String createdAt;
  final int totalOrders;
  final String? lastOrderAt;
  final int pendingPaymentPaise;

  const CustomerRecord({
    required this.id,
    required this.phone,
    required this.name,
    required this.createdAt,
    this.totalOrders = 0,
    this.lastOrderAt,
    this.pendingPaymentPaise = 0,
  });
}

class CustomerRepository {
  CustomerRecord _mapCustomerRow(Map<String, Object?> row) {
    return CustomerRecord(
      id: row['id'] as int,
      phone: row['phone'] as String,
      name: row['name'] as String,
      createdAt: row['created_at'] as String,
      totalOrders: (row['total_orders'] as int?) ?? 0,
      lastOrderAt: row['last_order_at'] as String?,
      pendingPaymentPaise: (row['pending_payment_paise'] as int?) ?? 0,
    );
  }

  Future<CustomerRecord?> findByPhone(String phone) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.rawQuery('''
      SELECT
        c.id,
        c.phone,
        c.name,
        c.created_at,
        COALESCE(SUM(CASE
          WHEN o.status != 'cancelled' THEN 1
          ELSE 0
        END), 0) AS total_orders,
        MAX(o.created_at) AS last_order_at,
        COALESCE(SUM(CASE
          WHEN o.is_paid = 0 AND o.status NOT IN ('cancelled', 'draft')
            THEN o.grand_total_paise
          ELSE 0
        END), 0) AS pending_payment_paise
      FROM customers c
      LEFT JOIN orders o ON o.customer_id = c.id
      WHERE c.phone = ? AND c.deleted_at IS NULL
      GROUP BY c.id
      LIMIT 1
    ''', [phone]);

    if (rows.isEmpty) return null;
    return _mapCustomerRow(rows.first);
  }

  Future<CustomerRecord> create({
    required String phone,
    required String name,
  }) async {
    final db = await AppDatabase.instance.database;
    final now = DateTime.now().toIso8601String();
    final id = await db.insert('customers', {
      'phone': phone,
      'name': name,
      'created_at': now,
      'updated_at': now,
    });

    return CustomerRecord(
      id: id,
      phone: phone,
      name: name,
      createdAt: now,
    );
  }

  Future<List<CustomerRecord>> getAll() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.rawQuery('''
      SELECT
        c.id,
        c.phone,
        c.name,
        c.created_at,
        COALESCE(SUM(CASE
          WHEN o.status != 'cancelled' THEN 1
          ELSE 0
        END), 0) AS total_orders,
        MAX(o.created_at) AS last_order_at,
        COALESCE(SUM(CASE
          WHEN o.is_paid = 0 AND o.status NOT IN ('cancelled', 'draft')
            THEN o.grand_total_paise
          ELSE 0
        END), 0) AS pending_payment_paise
      FROM customers c
      LEFT JOIN orders o ON o.customer_id = c.id
      WHERE c.deleted_at IS NULL
      GROUP BY c.id
      ORDER BY c.created_at DESC
    ''');

    return rows.map(_mapCustomerRow).toList();
  }

  Future<List<CustomerRecord>> search(String query) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.rawQuery('''
      SELECT
        c.id,
        c.phone,
        c.name,
        c.created_at,
        COALESCE(SUM(CASE
          WHEN o.status != 'cancelled' THEN 1
          ELSE 0
        END), 0) AS total_orders,
        MAX(o.created_at) AS last_order_at,
        COALESCE(SUM(CASE
          WHEN o.is_paid = 0 AND o.status NOT IN ('cancelled', 'draft')
            THEN o.grand_total_paise
          ELSE 0
        END), 0) AS pending_payment_paise
      FROM customers c
      LEFT JOIN orders o ON o.customer_id = c.id
      WHERE c.deleted_at IS NULL
        AND (c.name LIKE ? OR c.phone LIKE ?)
      GROUP BY c.id
      ORDER BY c.created_at DESC
    ''', ['%$query%', '%$query%']);

    return rows.map(_mapCustomerRow).toList();
  }

  Future<int> getTodayBirthdayCount() async {
    final db = await AppDatabase.instance.database;
    final today = DateTime.now();
    final month = today.month;
    final day = today.day;

    final result = await db.rawQuery('''
      SELECT COUNT(*) as count
      FROM customers
      WHERE deleted_at IS NULL
      AND strftime('%m', created_at) = ?
      AND strftime('%d', created_at) = ?
    ''', [month.toString().padLeft(2, '0'), day.toString().padLeft(2, '0')]);

    return result.first['count'] as int;
  }

  Future<CustomerRecord?> getById(int id) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.rawQuery('''
      SELECT
        c.id,
        c.phone,
        c.name,
        c.created_at,
        COALESCE(SUM(CASE
          WHEN o.status != 'cancelled' THEN 1
          ELSE 0
        END), 0) AS total_orders,
        MAX(o.created_at) AS last_order_at,
        COALESCE(SUM(CASE
          WHEN o.is_paid = 0 AND o.status NOT IN ('cancelled', 'draft')
            THEN o.grand_total_paise
          ELSE 0
        END), 0) AS pending_payment_paise
      FROM customers c
      LEFT JOIN orders o ON o.customer_id = c.id
      WHERE c.id = ? AND c.deleted_at IS NULL
      GROUP BY c.id
      LIMIT 1
    ''', [id]);

    if (rows.isEmpty) return null;
    return _mapCustomerRow(rows.first);
  }

  Future<CustomerRecord> update({
    required int id,
    required String phone,
    required String name,
  }) async {
    final db = await AppDatabase.instance.database;
    final now = DateTime.now().toIso8601String();

    // Check if phone is being changed
    final existingCustomer = await getById(id);
    if (existingCustomer != null && existingCustomer.phone != phone) {
      // Phone is being changed, check if new phone already exists
      final phoneConflict = await findByPhone(phone);
      if (phoneConflict != null && phoneConflict.id != id) {
        throw ArgumentError('Phone number already exists for another customer');
      }
    }

    await db.update(
      'customers',
      {
        'phone': phone,
        'name': name,
        'updated_at': now,
      },
      where: 'id = ?',
      whereArgs: [id],
    );

    final updated = await getById(id);
    if (updated == null) {
      throw StateError('Customer not found after update');
    }
    return updated;
  }

  Future<void> softDelete(int id) async {
    final db = await AppDatabase.instance.database;
    final now = DateTime.now().toIso8601String();

    await db.update(
      'customers',
      {'deleted_at': now},
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
    );
  }
}
