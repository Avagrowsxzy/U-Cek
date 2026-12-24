class Category {
  final int id;
  final String name;
  final String type; // expense | income
  final String icon;
  final String color; // hex "RRGGBB" tanpa '#'

  const Category({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'type': type,
        'icon': icon,
        'color': color,
      };

  factory Category.fromMap(Map<String, Object?> m) => Category(
        id: m['id'] as int,
        name: m['name'] as String,
        type: m['type'] as String,
        icon: m['icon'] as String,
        color: m['color'] as String,
      );
}

class Tx {
  final int? id;
  final String type; // income | expense
  final int amount;
  final int categoryId;
  final String? note;
  final String date; // yyyy-MM-dd
  final String source; // manual | scan
  final String? receiptPath;

  const Tx({
    this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    this.note,
    required this.date,
    this.source = 'manual',
    this.receiptPath,
  });

  DateTime get dateTime => DateTime.parse(date);

  Tx copyWith({
    int? id,
    String? type,
    int? amount,
    int? categoryId,
    String? note,
    String? date,
    String? source,
    String? receiptPath,
  }) =>
      Tx(
        id: id ?? this.id,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        categoryId: categoryId ?? this.categoryId,
        note: note ?? this.note,
        date: date ?? this.date,
        source: source ?? this.source,
        receiptPath: receiptPath ?? this.receiptPath,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'type': type,
        'amount': amount,
        'categoryId': categoryId,
        'note': note,
        'date': date,
        'source': source,
        'receiptPath': receiptPath,
      };

  factory Tx.fromMap(Map<String, Object?> m) => Tx(
        id: m['id'] as int,
        type: m['type'] as String,
        amount: m['amount'] as int,
        categoryId: m['categoryId'] as int,
        note: m['note'] as String?,
        date: m['date'] as String,
        source: m['source'] as String? ?? 'manual',
        receiptPath: m['receiptPath'] as String?,
      );
}

/// Kategori bawaan; warna & ikon mengikuti desain.
const kDefaultCategories = <Category>[
  Category(id: 1, name: 'Makan', type: 'expense', icon: 'food', color: '335C67'),
  Category(id: 2, name: 'Transport', type: 'expense', icon: 'ride', color: '9E3D2F'),
  Category(id: 3, name: 'Jajan', type: 'expense', icon: 'cup', color: '8FB3B0'),
  Category(id: 4, name: 'Gaji', type: 'income', icon: 'cash', color: '0B6B47'),
  Category(id: 5, name: 'Uang Saku', type: 'income', icon: 'wallet', color: '2E9E74'),
  Category(id: 6, name: 'Lainnya', type: 'expense', icon: 'other', color: '8A5A14'),
  Category(id: 7, name: 'Lainnya', type: 'income', icon: 'other', color: '5B6762'),
];

/// Pilihan warna & ikon untuk kategori buatan pengguna.
const kCategoryColors = ['335C67', 'E09F3E', '9E3D2F', '8FB3B0', '0B6B47', '5B6762', '8A5A14', '2E9E74'];
const kCategoryIcons = ['food', 'ride', 'cup', 'cash', 'wallet', 'other', 'shop', 'bill', 'health', 'gift'];
