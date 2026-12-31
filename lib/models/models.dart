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

class Wallet {
  final int id;
  final String name;
  final String logo; // slug assets/wallet_logos/, 'cash', atau '' (badge huruf)
  final int initial;
  final int sort;

  const Wallet({
    required this.id,
    required this.name,
    required this.logo,
    this.initial = 0,
    this.sort = 0,
  });

  Wallet copyWith({String? name, String? logo, int? initial, int? sort}) => Wallet(
        id: id,
        name: name ?? this.name,
        logo: logo ?? this.logo,
        initial: initial ?? this.initial,
        sort: sort ?? this.sort,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'logo': logo,
        'initial': initial,
        'sort': sort,
      };

  factory Wallet.fromMap(Map<String, Object?> m) => Wallet(
        id: m['id'] as int,
        name: m['name'] as String,
        logo: m['logo'] as String? ?? '',
        initial: m['initial'] as int? ?? 0,
        sort: m['sort'] as int? ?? 0,
      );
}

class Transfer {
  final int? id;
  final int fromId;
  final int toId;
  final int amount;
  final String date; // yyyy-MM-dd
  final String? note;

  const Transfer({
    this.id,
    required this.fromId,
    required this.toId,
    required this.amount,
    required this.date,
    this.note,
  });

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'fromId': fromId,
        'toId': toId,
        'amount': amount,
        'date': date,
        'note': note,
      };

  factory Transfer.fromMap(Map<String, Object?> m) => Transfer(
        id: m['id'] as int,
        fromId: m['fromId'] as int,
        toId: m['toId'] as int,
        amount: m['amount'] as int,
        date: m['date'] as String,
        note: m['note'] as String?,
      );
}

class Tx {
  final int? id;
  final String type; // income | expense
  final int amount;
  final int categoryId;
  final int walletId;
  final String? note;
  final String date; // yyyy-MM-dd
  final String source; // manual | scan
  final String? receiptPath;

  const Tx({
    this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    this.walletId = 1,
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
    int? walletId,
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
        walletId: walletId ?? this.walletId,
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
        'walletId': walletId,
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
        walletId: m['walletId'] as int? ?? 1,
        note: m['note'] as String?,
        date: m['date'] as String,
        source: m['source'] as String? ?? 'manual',
        receiptPath: m['receiptPath'] as String?,
      );
}

/// Dompet bawaan saat pertama kali / reset.
const kDefaultWallets = <Wallet>[
  Wallet(id: 1, name: 'Cash', logo: 'cash', sort: 0),
  Wallet(id: 2, name: 'Dana', logo: 'dana', sort: 1),
  Wallet(id: 3, name: 'ShopeePay', logo: 'shopee-pay', sort: 2),
  Wallet(id: 4, name: 'Gopay', logo: 'gopay', sort: 3),
];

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
