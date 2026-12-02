import 'package:flutter/material.dart';
import '../models/pantry_item.dart';
import '../services/storage_service.dart';
import 'add_edit_screen.dart';
import 'detail_screen.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  final StorageService _storage = StorageService();
  List<PantryItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final loaded = await _storage.loadItems();
    setState(() {
      _items = PantryItem.sortItems(loaded);
      _isLoading = false;
    });
  }

  Future<void> _saveAndRefresh(List<PantryItem> updated) async {
    final sorted = PantryItem.sortItems(updated);
    await _storage.saveItems(sorted);
    setState(() {
      _items = sorted;
    });
  }

  Future<void> _openAddScreen() async {
    final newItem = await Navigator.push<PantryItem>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditScreen()),
    );
    if (newItem != null) {
      await _saveAndRefresh([..._items, newItem]);
    }
  }

  Future<void> _openDetailScreen(PantryItem item) async {
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(item: item)),
    );
    if (result == 'delete') {
      final remaining = _items.where((e) => e.id != item.id).toList();
      await _saveAndRefresh(remaining);
    } else if (result is PantryItem) {
      final replaced =
          _items.map((e) => e.id == result.id ? result : e).toList();
      await _saveAndRefresh(replaced);
    }
  }

  Color _statusColor(ExpiryStatus status) {
    switch (status) {
      case ExpiryStatus.expired:
        return Colors.red.shade700;
      case ExpiryStatus.soon:
        return Colors.orange.shade800;
      case ExpiryStatus.ok:
        return Colors.green.shade700;
    }
  }

  String _statusLabel(ExpiryStatus status) {
    switch (status) {
      case ExpiryStatus.expired:
        return 'Expired';
      case ExpiryStatus.soon:
        return 'Soon';
      case ExpiryStatus.ok:
        return 'OK';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('PocketPantry (${_items.length})'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(
                  child: Text(
                    'Your pantry is empty',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    final status = item.status();
                    final color = _statusColor(status);

                    return Card(
                      elevation: 1,
                      child: ListTile(
                        onTap: () => _openDetailScreen(item),
                        title: Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${item.daysText()}  •  ${item.formattedQuantity}',
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: color),
                          ),
                          child: Text(
                            _statusLabel(status),
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddScreen,
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }
}
