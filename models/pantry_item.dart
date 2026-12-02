enum ExpiryStatus { expired, soon, ok }

class PantryItem {
  final String id;
  final String name;
  final DateTime expiryDate;
  final int quantity;
  final String unit;
  final String? barcode;

  PantryItem({
    required this.id,
    required this.name,
    required this.expiryDate,
    required this.quantity,
    required this.unit,
    this.barcode,
  });

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  int daysLeft([DateTime? referenceDate]) {
    final today = dateOnly(referenceDate ?? DateTime.now());
    final expiry = dateOnly(expiryDate);
    return expiry.difference(today).inDays;
  }

  ExpiryStatus status([DateTime? referenceDate]) {
    final d = daysLeft(referenceDate);
    if (d < 0) return ExpiryStatus.expired;
    if (d <= 2) return ExpiryStatus.soon;
    return ExpiryStatus.ok;
  }

  String daysText([DateTime? referenceDate]) {
    final d = daysLeft(referenceDate);
    if (d == 0) return 'today';
    if (d == 1) return 'in 1 day';
    if (d > 1) return 'in $d days';
    if (d == -1) return '1 day ago';
    return '${d.abs()} days ago';
  }

  String get formattedQuantity => '$quantity $unit';

  static List<PantryItem> sortItems(
    List<PantryItem> items, [
    DateTime? referenceDate,
  ]) {
    final sorted = List<PantryItem>.from(items);
    sorted.sort((a, b) {
      final cmpDays = a.daysLeft(referenceDate).compareTo(b.daysLeft(referenceDate));
      if (cmpDays != 0) return cmpDays;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return sorted;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'expiryDate': dateOnly(expiryDate).toIso8601String(),
        'quantity': quantity,
        'unit': unit,
        'barcode': barcode,
      };

  factory PantryItem.fromJson(Map<String, dynamic> json) => PantryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        expiryDate: DateTime.parse(json['expiryDate'] as String),
        quantity: json['quantity'] as int,
        unit: json['unit'] as String,
        barcode: json['barcode'] as String?,
      );
}
