import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'floraprise_go.db');

    return openDatabase(
      path,
      version: 12,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE customers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            phone TEXT NOT NULL UNIQUE,
            name TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            deleted_at TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            code TEXT,
            name TEXT NOT NULL,
            category TEXT NOT NULL DEFAULT 'Other',
            selling_price_paise INTEGER NOT NULL,
            purchase_price_paise INTEGER,
            gst_percent INTEGER NOT NULL DEFAULT 12,
            sku TEXT,
            barcode TEXT,
            manufacturer_barcode TEXT,
            floraprise_barcode TEXT,
            default_unit TEXT NOT NULL DEFAULT 'Piece',
            track_inventory INTEGER NOT NULL DEFAULT 0,
            min_stock INTEGER NOT NULL DEFAULT 0,
            supplier TEXT,
            notes TEXT,
            is_favorite INTEGER NOT NULL DEFAULT 0,
            active INTEGER NOT NULL DEFAULT 1,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            deleted_at TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE designs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            bouquet_id TEXT NOT NULL UNIQUE,
            image_path TEXT,
            description TEXT NOT NULL,
            selling_price_paise INTEGER,
            flowers TEXT,
            occasion TEXT,
            color TEXT,
            collection TEXT,
            notes TEXT,
            status TEXT NOT NULL DEFAULT 'draft',
            is_favorite INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            deleted_at TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE inventory_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            product_id INTEGER NOT NULL,
            current_qty INTEGER NOT NULL DEFAULT 0,
            min_qty INTEGER NOT NULL DEFAULT 0,
            updated_at TEXT NOT NULL,
            FOREIGN KEY(product_id) REFERENCES products(id)
          )
        ''');

        await db.execute('''
          CREATE TABLE inventory_transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            product_id INTEGER NOT NULL,
            order_id INTEGER,
            order_line_id INTEGER,
            txn_type TEXT NOT NULL,
            qty INTEGER NOT NULL,
            purchase_price_paise INTEGER,
            supplier TEXT,
            source TEXT NOT NULL DEFAULT 'Manual',
            reason TEXT,
            note TEXT,
            created_at TEXT NOT NULL,
            FOREIGN KEY(product_id) REFERENCES products(id),
            FOREIGN KEY(order_id) REFERENCES orders(id)
          )
        ''');

        await db.execute('''
          CREATE TABLE orders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_no TEXT NOT NULL UNIQUE,
            source TEXT NOT NULL DEFAULT 'walkIn',
            channel TEXT NOT NULL DEFAULT 'retail',
            fulfilment_type TEXT NOT NULL,
            status TEXT NOT NULL,
            customer_id INTEGER,
            customer_phone TEXT,
            customer_name TEXT,
            occasion TEXT,
            recipient_name TEXT,
            recipient_phone TEXT,
            delivery_address TEXT,
            delivery_pincode TEXT,
            delivery_landmark TEXT,
            card_message TEXT,
            special_instructions TEXT,
            scheduled_at TEXT,
            delivery_slot TEXT,
            website_order_number TEXT,
            corporate_account TEXT,
            corporate_department TEXT,
            corporate_employee_name TEXT,
            corporate_occasion TEXT,
            marketplace_name TEXT,
            marketplace_order_id TEXT,
            marketplace_status TEXT,
            relay_partner_name TEXT,
            relay_partner_phone TEXT,
            relay_partner_email TEXT,
            relay_partner_order_number TEXT,
            relay_token TEXT,
            relay_status TEXT,
            relay_sent_at TEXT,
            relay_accepted_at TEXT,
            relay_delivered_at TEXT,
            settlement_status TEXT,
            settlement_amount_paise INTEGER,
            commission_amount_paise INTEGER,
            is_paid INTEGER NOT NULL DEFAULT 0,
            subtotal_paise INTEGER NOT NULL DEFAULT 0,
            gst_total_paise INTEGER NOT NULL DEFAULT 0,
            discount_total_paise INTEGER NOT NULL DEFAULT 0,
            round_off_paise INTEGER NOT NULL DEFAULT 0,
            grand_total_paise INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            confirmed_at TEXT,
            FOREIGN KEY(customer_id) REFERENCES customers(id)
          )
        ''');

        await db.execute('''
          CREATE TABLE order_timeline_events (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_id INTEGER NOT NULL,
            status TEXT NOT NULL,
            notes TEXT,
            created_at TEXT NOT NULL,
            created_by TEXT NOT NULL DEFAULT 'system',
            FOREIGN KEY(order_id) REFERENCES orders(id)
          )
        ''');

        await db.execute('''
          CREATE TABLE relay_action_links (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_id INTEGER NOT NULL,
            relay_token TEXT NOT NULL,
            action_name TEXT NOT NULL,
            secure_link_path TEXT NOT NULL,
            template_channel TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'prepared',
            created_at TEXT NOT NULL,
            FOREIGN KEY(order_id) REFERENCES orders(id)
          )
        ''');

        await db.execute('''
          CREATE TABLE order_lines (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_id INTEGER NOT NULL,
            product_id INTEGER,
            design_ref TEXT,
            description TEXT NOT NULL,
            qty INTEGER NOT NULL,
            unit_price_paise INTEGER NOT NULL,
            gst_percent INTEGER NOT NULL,
            discount_paise INTEGER NOT NULL DEFAULT 0,
            line_subtotal_paise INTEGER NOT NULL,
            line_gst_paise INTEGER NOT NULL,
            line_total_paise INTEGER NOT NULL,
            source TEXT NOT NULL,
            FOREIGN KEY(order_id) REFERENCES orders(id),
            FOREIGN KEY(product_id) REFERENCES products(id)
          )
        ''');

        await db.execute('''
          CREATE TABLE order_payments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_id INTEGER NOT NULL,
            method TEXT NOT NULL,
            amount_paise INTEGER NOT NULL,
            reference TEXT,
            created_at TEXT NOT NULL,
            FOREIGN KEY(order_id) REFERENCES orders(id)
          )
        ''');

        await db.execute('''
          CREATE TABLE scheduler_tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            type TEXT NOT NULL,
            category TEXT NOT NULL,
            priority TEXT NOT NULL DEFAULT 'normal',
            status TEXT NOT NULL DEFAULT 'pending',
            scheduled_at TEXT NOT NULL,
            deadline_at TEXT,
            notes TEXT,
            linked_customer_id INTEGER,
            linked_order_id INTEGER,
            assigned_staff_id INTEGER,
            producer TEXT NOT NULL,
            source_ref TEXT,
            requires_confirmation INTEGER NOT NULL DEFAULT 0,
            started_at TEXT,
            completed_at TEXT,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            deleted_at TEXT,
            FOREIGN KEY(linked_customer_id) REFERENCES customers(id),
            FOREIGN KEY(linked_order_id) REFERENCES orders(id)
          )
        ''');

        await db.execute('''
          CREATE TABLE scheduler_notification_jobs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            task_id INTEGER NOT NULL,
            action TEXT NOT NULL,
            run_at TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'pending',
            payload_json TEXT,
            created_at TEXT NOT NULL,
            FOREIGN KEY(task_id) REFERENCES scheduler_tasks(id)
          )
        ''');

        await db.execute('''
          CREATE TABLE receipt_jobs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_id INTEGER NOT NULL,
            payload_json TEXT NOT NULL,
            status TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE whatsapp_share_jobs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_id INTEGER NOT NULL,
            payload_json TEXT NOT NULL,
            status TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE barcode_lookup_audit (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            barcode TEXT NOT NULL,
            matched_product_id INTEGER,
            requested_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute(
          'CREATE INDEX idx_orders_type_status ON orders(fulfilment_type, status)',
        );
        await db.execute(
          'CREATE INDEX idx_products_active_category ON products(active, category)',
        );
        await db.execute(
          "CREATE UNIQUE INDEX idx_products_sku_unique_active ON products(sku) WHERE sku IS NOT NULL AND TRIM(sku) <> '' AND deleted_at IS NULL",
        );
        await db.execute(
          "CREATE UNIQUE INDEX idx_products_manufacturer_barcode_unique_active ON products(manufacturer_barcode) WHERE manufacturer_barcode IS NOT NULL AND TRIM(manufacturer_barcode) <> '' AND deleted_at IS NULL",
        );
        await db.execute(
          "CREATE UNIQUE INDEX idx_products_floraprise_barcode_unique_active ON products(floraprise_barcode) WHERE floraprise_barcode IS NOT NULL AND TRIM(floraprise_barcode) <> '' AND deleted_at IS NULL",
        );
        await db.execute(
            'CREATE INDEX idx_orders_created_at ON orders(created_at)');
        await db.execute('CREATE INDEX idx_orders_status ON orders(status)');
        await db.execute('CREATE INDEX idx_orders_source ON orders(source)');
        await db.execute('CREATE INDEX idx_orders_channel ON orders(channel)');
        await db.execute('CREATE INDEX idx_orders_paid ON orders(is_paid)');
        await db.execute(
            'CREATE INDEX idx_orders_search_order_no ON orders(order_no)');
        await db.execute(
            'CREATE INDEX idx_orders_search_customer_phone ON orders(customer_phone)');
        await db.execute(
            'CREATE INDEX idx_orders_search_recipient ON orders(recipient_name)');
        await db.execute(
            'CREATE INDEX idx_orders_search_website_order ON orders(website_order_number)');
        await db.execute(
            'CREATE INDEX idx_orders_search_marketplace_order ON orders(marketplace_order_id)');
        await db.execute(
            'CREATE INDEX idx_orders_search_relay_partner ON orders(relay_partner_name)');
        await db.execute('CREATE INDEX idx_customer_phone ON customers(phone)');
        await db.execute(
          'CREATE INDEX idx_designs_active ON designs(deleted_at, updated_at)',
        );
        await db.execute(
          'CREATE INDEX idx_designs_search ON designs(bouquet_id, description, flowers, occasion)',
        );
        await db.execute(
            'CREATE INDEX idx_order_lines_order ON order_lines(order_id)');
        await db.execute(
          'CREATE INDEX idx_inventory_transactions_product_created ON inventory_transactions(product_id, created_at DESC)',
        );
        await db.execute(
          'CREATE INDEX idx_timeline_order_created ON order_timeline_events(order_id, created_at)',
        );
        await db.execute(
          'CREATE INDEX idx_scheduler_tasks_operational ON scheduler_tasks(status, scheduled_at)',
        );
        await db.execute(
          'CREATE INDEX idx_scheduler_tasks_type_date ON scheduler_tasks(type, scheduled_at)',
        );
        await db.execute(
          'CREATE INDEX idx_scheduler_tasks_order ON scheduler_tasks(linked_order_id)',
        );
        await db.execute(
          'CREATE INDEX idx_scheduler_tasks_customer ON scheduler_tasks(linked_customer_id)',
        );
        await db.execute(
          'CREATE UNIQUE INDEX idx_scheduler_tasks_producer_ref ON scheduler_tasks(producer, source_ref) WHERE source_ref IS NOT NULL',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS scheduler_tasks (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT NOT NULL,
              type TEXT NOT NULL,
              category TEXT NOT NULL,
              priority TEXT NOT NULL DEFAULT 'normal',
              status TEXT NOT NULL DEFAULT 'pending',
              scheduled_at TEXT NOT NULL,
              deadline_at TEXT,
              notes TEXT,
              linked_customer_id INTEGER,
              linked_order_id INTEGER,
              assigned_staff_id INTEGER,
              producer TEXT NOT NULL,
              source_ref TEXT,
              requires_confirmation INTEGER NOT NULL DEFAULT 0,
              started_at TEXT,
              completed_at TEXT,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              deleted_at TEXT,
              FOREIGN KEY(linked_customer_id) REFERENCES customers(id),
              FOREIGN KEY(linked_order_id) REFERENCES orders(id)
            )
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS scheduler_notification_jobs (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              task_id INTEGER NOT NULL,
              action TEXT NOT NULL,
              run_at TEXT NOT NULL,
              status TEXT NOT NULL DEFAULT 'pending',
              payload_json TEXT,
              created_at TEXT NOT NULL,
              FOREIGN KEY(task_id) REFERENCES scheduler_tasks(id)
            )
          ''');

          final hasLegacyTable = await db.rawQuery(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='scheduler_entries'",
          );

          if (hasLegacyTable.isNotEmpty) {
            await db.execute('''
              INSERT INTO scheduler_tasks (
                title,
                type,
                category,
                priority,
                status,
                scheduled_at,
                notes,
                linked_order_id,
                producer,
                source_ref,
                requires_confirmation,
                created_at,
                updated_at
              )
              SELECT
                title,
                entry_type,
                CASE
                  WHEN entry_type = 'delivery' THEN 'delivery'
                  WHEN entry_type = 'pickup' THEN 'delivery'
                  ELSE 'operational'
                END,
                'normal',
                status,
                due_at,
                note,
                order_id,
                'walkIn',
                'walkin_' || order_id || '_' || entry_type,
                0,
                created_at,
                created_at
              FROM scheduler_entries
            ''');
          }

          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_scheduler_tasks_operational ON scheduler_tasks(status, scheduled_at)',
          );
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_scheduler_tasks_type_date ON scheduler_tasks(type, scheduled_at)',
          );
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_scheduler_tasks_order ON scheduler_tasks(linked_order_id)',
          );
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_scheduler_tasks_customer ON scheduler_tasks(linked_customer_id)',
          );
          await db.execute(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_scheduler_tasks_producer_ref ON scheduler_tasks(producer, source_ref) WHERE source_ref IS NOT NULL',
          );
        }

        if (oldVersion < 3) {
          await db.execute(
              "ALTER TABLE orders ADD COLUMN source TEXT NOT NULL DEFAULT 'walkIn'");
          await db.execute(
              "ALTER TABLE orders ADD COLUMN channel TEXT NOT NULL DEFAULT 'retail'");
          await db.execute(
              'ALTER TABLE orders ADD COLUMN website_order_number TEXT');
          await db
              .execute('ALTER TABLE orders ADD COLUMN corporate_account TEXT');
          await db.execute(
              'ALTER TABLE orders ADD COLUMN corporate_department TEXT');
          await db.execute(
              'ALTER TABLE orders ADD COLUMN corporate_employee_name TEXT');
          await db
              .execute('ALTER TABLE orders ADD COLUMN corporate_occasion TEXT');
          await db
              .execute('ALTER TABLE orders ADD COLUMN marketplace_name TEXT');
          await db.execute(
              'ALTER TABLE orders ADD COLUMN marketplace_order_id TEXT');
          await db
              .execute('ALTER TABLE orders ADD COLUMN marketplace_status TEXT');
          await db
              .execute('ALTER TABLE orders ADD COLUMN relay_partner_name TEXT');
          await db.execute(
              'ALTER TABLE orders ADD COLUMN relay_partner_phone TEXT');
          await db.execute(
              'ALTER TABLE orders ADD COLUMN relay_partner_email TEXT');
          await db.execute(
              'ALTER TABLE orders ADD COLUMN relay_partner_order_number TEXT');
          await db.execute('ALTER TABLE orders ADD COLUMN relay_token TEXT');
          await db.execute('ALTER TABLE orders ADD COLUMN relay_status TEXT');
          await db.execute('ALTER TABLE orders ADD COLUMN relay_sent_at TEXT');
          await db
              .execute('ALTER TABLE orders ADD COLUMN relay_accepted_at TEXT');
          await db
              .execute('ALTER TABLE orders ADD COLUMN relay_delivered_at TEXT');
          await db
              .execute('ALTER TABLE orders ADD COLUMN settlement_status TEXT');
          await db.execute(
              'ALTER TABLE orders ADD COLUMN settlement_amount_paise INTEGER');
          await db.execute(
              'ALTER TABLE orders ADD COLUMN commission_amount_paise INTEGER');
          await db.execute(
              'ALTER TABLE orders ADD COLUMN is_paid INTEGER NOT NULL DEFAULT 0');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS order_timeline_events (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              order_id INTEGER NOT NULL,
              status TEXT NOT NULL,
              notes TEXT,
              created_at TEXT NOT NULL,
              created_by TEXT NOT NULL DEFAULT 'system',
              FOREIGN KEY(order_id) REFERENCES orders(id)
            )
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS relay_action_links (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              order_id INTEGER NOT NULL,
              relay_token TEXT NOT NULL,
              action_name TEXT NOT NULL,
              secure_link_path TEXT NOT NULL,
              template_channel TEXT NOT NULL,
              status TEXT NOT NULL DEFAULT 'prepared',
              created_at TEXT NOT NULL,
              FOREIGN KEY(order_id) REFERENCES orders(id)
            )
          ''');

          await db.execute('''
            INSERT INTO order_timeline_events(order_id, status, notes, created_at, created_by)
            SELECT o.id, 'created', 'Backfilled timeline created event', o.created_at, 'migration'
            FROM orders o
            WHERE NOT EXISTS (
              SELECT 1 FROM order_timeline_events t WHERE t.order_id = o.id
            )
          ''');

          await db.execute('''
            INSERT INTO order_timeline_events(order_id, status, notes, created_at, created_by)
            SELECT o.id, 'confirmed', 'Backfilled confirmation event', o.confirmed_at, 'migration'
            FROM orders o
            WHERE o.confirmed_at IS NOT NULL
              AND NOT EXISTS (
                SELECT 1 FROM order_timeline_events t
                WHERE t.order_id = o.id AND t.status = 'confirmed'
              )
          ''');

          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_orders_created_at ON orders(created_at)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_orders_source ON orders(source)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_orders_channel ON orders(channel)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_orders_paid ON orders(is_paid)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_orders_search_order_no ON orders(order_no)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_orders_search_customer_phone ON orders(customer_phone)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_orders_search_recipient ON orders(recipient_name)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_orders_search_website_order ON orders(website_order_number)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_orders_search_marketplace_order ON orders(marketplace_order_id)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_orders_search_relay_partner ON orders(relay_partner_name)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_timeline_order_created ON order_timeline_events(order_id, created_at)');
        }

        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS settings (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL,
              updated_at TEXT NOT NULL
            )
          ''');
        }

        if (oldVersion < 5) {
          await db.execute('ALTER TABLE customers ADD COLUMN deleted_at TEXT');
        }

        if (oldVersion < 6) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS designs (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              bouquet_id TEXT NOT NULL UNIQUE,
              image_path TEXT,
              description TEXT NOT NULL,
              selling_price_paise INTEGER,
              flowers TEXT,
              occasion TEXT,
              color TEXT,
              collection TEXT,
              notes TEXT,
              status TEXT NOT NULL DEFAULT 'draft',
              is_favorite INTEGER NOT NULL DEFAULT 0,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              deleted_at TEXT
            )
          ''');

          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_designs_active ON designs(deleted_at, updated_at)',
          );
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_designs_search ON designs(bouquet_id, description, flowers, occasion)',
          );
        }

        if (oldVersion < 7) {
          await db.execute('ALTER TABLE designs ADD COLUMN collection TEXT');
          await db.execute(
            "ALTER TABLE designs ADD COLUMN status TEXT NOT NULL DEFAULT 'draft'",
          );
          await db.execute(
            "UPDATE designs SET status = 'draft' WHERE status IS NULL OR TRIM(status) = ''",
          );
        }

        if (oldVersion < 8) {
          await db.execute('ALTER TABLE orders ADD COLUMN delivery_slot TEXT');
        }

        if (oldVersion < 9) {
          await db.execute(
              "ALTER TABLE products ADD COLUMN category TEXT NOT NULL DEFAULT 'Other'");
          await db.execute(
              'ALTER TABLE products ADD COLUMN purchase_price_paise INTEGER');
          await db.execute('ALTER TABLE products ADD COLUMN sku TEXT');
          await db.execute(
              'ALTER TABLE products ADD COLUMN manufacturer_barcode TEXT');
          await db.execute(
              'ALTER TABLE products ADD COLUMN floraprise_barcode TEXT');
          await db.execute(
              'ALTER TABLE products ADD COLUMN track_inventory INTEGER NOT NULL DEFAULT 0');
          await db.execute(
              'ALTER TABLE products ADD COLUMN min_stock INTEGER NOT NULL DEFAULT 0');
          await db.execute('ALTER TABLE products ADD COLUMN supplier TEXT');
          await db.execute('ALTER TABLE products ADD COLUMN notes TEXT');
          await db.execute(
              'ALTER TABLE products ADD COLUMN is_favorite INTEGER NOT NULL DEFAULT 0');
          await db.execute('ALTER TABLE products ADD COLUMN deleted_at TEXT');

          await db.execute(
            "UPDATE products SET sku = code WHERE (sku IS NULL OR TRIM(sku) = '') AND code IS NOT NULL AND TRIM(code) <> ''",
          );
          await db.execute(
            "UPDATE products SET manufacturer_barcode = barcode WHERE (manufacturer_barcode IS NULL OR TRIM(manufacturer_barcode) = '') AND barcode IS NOT NULL AND TRIM(barcode) <> ''",
          );
          await db.execute(
            "UPDATE products SET floraprise_barcode = 'FLR-' || id WHERE floraprise_barcode IS NULL OR TRIM(floraprise_barcode) = ''",
          );
          await db.execute(
            'UPDATE products SET min_stock = COALESCE((SELECT min_qty FROM inventory_items i WHERE i.product_id = products.id LIMIT 1), 0) WHERE COALESCE(min_stock, 0) = 0',
          );

          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_products_active_category ON products(active, category)',
          );
          await db.execute(
            "CREATE UNIQUE INDEX IF NOT EXISTS idx_products_sku_unique_active ON products(sku) WHERE sku IS NOT NULL AND TRIM(sku) <> '' AND deleted_at IS NULL",
          );
          await db.execute(
            "CREATE UNIQUE INDEX IF NOT EXISTS idx_products_manufacturer_barcode_unique_active ON products(manufacturer_barcode) WHERE manufacturer_barcode IS NOT NULL AND TRIM(manufacturer_barcode) <> '' AND deleted_at IS NULL",
          );
          await db.execute(
            "CREATE UNIQUE INDEX IF NOT EXISTS idx_products_floraprise_barcode_unique_active ON products(floraprise_barcode) WHERE floraprise_barcode IS NOT NULL AND TRIM(floraprise_barcode) <> '' AND deleted_at IS NULL",
          );
        }

        if (oldVersion < 10) {
          await db.execute(
            "ALTER TABLE products ADD COLUMN default_unit TEXT NOT NULL DEFAULT 'Piece'",
          );
          await db.execute(
            "UPDATE products SET default_unit = 'Piece' WHERE default_unit IS NULL OR TRIM(default_unit) = ''",
          );
        }

        if (oldVersion < 11) {
          await db.execute(
            "ALTER TABLE inventory_transactions ADD COLUMN source TEXT NOT NULL DEFAULT 'Manual'",
          );
          await db.execute(
            'ALTER TABLE inventory_transactions ADD COLUMN reason TEXT',
          );
          await db.execute(
            "UPDATE inventory_transactions SET source = 'Walk-in Sale' WHERE txn_type = 'sale' AND order_id IS NOT NULL",
          );
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_inventory_transactions_product_created ON inventory_transactions(product_id, created_at DESC)',
          );
        }

        if (oldVersion < 12) {
          await db.execute(
            'ALTER TABLE inventory_transactions ADD COLUMN purchase_price_paise INTEGER',
          );
          await db.execute(
            'ALTER TABLE inventory_transactions ADD COLUMN supplier TEXT',
          );
        }
      },
    );
  }
}
