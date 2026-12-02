import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/models/pantry_item.dart';

void main() {
  final today = DateTime(2026, 12, 2);

  PantryItem makeItem(String name, int offsetDays) {
    return PantryItem(
      id: name,
      name: name,
      expiryDate: today.add(Duration(days: offsetDays)),
      quantity: 1,
      unit: 'pcs',
    );
  }

  group('Status rule (threshold = 2 days)', () {
    test('daysLeft = -1 returns Expired', () {
      final item = makeItem('Milk', -1);
      expect(item.daysLeft(today), -1);
      expect(item.status(today), ExpiryStatus.expired);
    });

    test('daysLeft = 0 returns Soon', () {
      final item = makeItem('Yogurt', 0);
      expect(item.daysLeft(today), 0);
      expect(item.status(today), ExpiryStatus.soon);
    });

    test('daysLeft = 2 (threshold) returns Soon', () {
      final item = makeItem('Chicken', 2);
      expect(item.daysLeft(today), 2);
      expect(item.status(today), ExpiryStatus.soon);
    });

    test('daysLeft = 3 (threshold + 1) returns OK', () {
      final item = makeItem('Rice', 3);
      expect(item.daysLeft(today), 3);
      expect(item.status(today), ExpiryStatus.ok);
    });
  });

  group('Sort rule (by expiry date ascending, tie-break name A-Z)', () {
    test('sorts by fewest days left first and breaks ties alphabetically', () {
      final items = [
        makeItem('Pasta', 5),
        makeItem('Zucchini', 1),
        makeItem('Apple', 1),
        makeItem('Bread', -1),
      ];

      final sorted = PantryItem.sortItems(items, today);

      expect(sorted.map((e) => e.name).toList(), [
        'Bread',
        'Apple',
        'Zucchini',
        'Pasta',
      ]);
    });
  });
}
