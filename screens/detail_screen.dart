import 'package:flutter/material.dart';
import '../models/pantry_item.dart';
import 'add_edit_screen.dart';

class DetailScreen extends StatefulWidget {
  final PantryItem item;

  const DetailScreen({super.key, required this.item});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late PantryItem _currentItem;
  bool _wasEdited = false;

  @override
  void initState() {
    super.initState();
    _currentItem = widget.item;
  }

  String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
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

  Future<void> _editItem() async {
    final updated = await Navigator.push<PantryItem>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditScreen(existingItem: _currentItem),
      ),
    );
    if (updated != null) {
      setState(() {
        _currentItem = updated;
        _wasEdited = true;
      });
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${_currentItem.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      Navigator.pop(context, 'delete');
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _currentItem.status();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.pop(context, _wasEdited ? _currentItem : null);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Item Details'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () =>
                Navigator.pop(context, _wasEdited ? _currentItem : null),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentItem.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const Divider(height: 24),
                      _detailRow('Status',
                          '${_statusLabel(status)} (${_currentItem.daysText()})'),
                      _detailRow(
                          'Expiry Date', _formatDate(_currentItem.expiryDate)),
                      _detailRow('Quantity', _currentItem.formattedQuantity),
                      if (_currentItem.barcode != null &&
                          _currentItem.barcode!.isNotEmpty)
                        _detailRow('Barcode', _currentItem.barcode!),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _editItem,
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _confirmDelete,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                      ),
                      icon: const Icon(Icons.delete),
                      label: const Text('Delete'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
