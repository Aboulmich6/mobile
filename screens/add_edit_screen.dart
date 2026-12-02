import 'package:flutter/material.dart';
import '../models/pantry_item.dart';
import '../services/barcode_service.dart';

class AddEditScreen extends StatefulWidget {
  final PantryItem? existingItem;

  const AddEditScreen({super.key, this.existingItem});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _barcodeController;
  late TextEditingController _nameController;
  late TextEditingController _quantityController;

  DateTime? _selectedDate;
  String _selectedUnit = 'pcs';
  final List<String> _units = ['pcs', 'kg', 'L'];

  bool _isLookingUp = false;
  String? _barcodeMessage;
  String? _dateError;

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _barcodeController = TextEditingController(text: item?.barcode ?? '');
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(
      text: item != null ? item.quantity.toString() : '',
    );
    _selectedDate = item?.expiryDate;
    if (item != null && _units.contains(item.unit)) {
      _selectedUnit = item.unit;
    }
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _lookupBarcode() async {
    setState(() {
      _isLookingUp = true;
      _barcodeMessage = null;
    });

    final result = await BarcodeService.lookup(_barcodeController.text);

    if (!mounted) return;
    setState(() {
      _isLookingUp = false;
      if (result.productName != null) {
        _nameController.text = result.productName!;
        _barcodeMessage = null;
      } else {
        _barcodeMessage = result.errorMessage;
      }
    });
  }

  Future<void> _pickDate() async {
    final today = PantryItem.dateOnly(DateTime.now());
    final initial = _selectedDate ?? today;
    final firstDate = _isEditing
        ? (initial.isBefore(today) ? initial : DateTime(2000))
        : today;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(firstDate) ? firstDate : initial,
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = PantryItem.dateOnly(picked);
        _dateError = null;
      });
    }
  }

  String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  void _save() {
    final today = PantryItem.dateOnly(DateTime.now());
    String? dateValidationError;

    if (_selectedDate == null) {
      dateValidationError = 'Please select an expiry date';
    } else if (!_isEditing && _selectedDate!.isBefore(today)) {
      dateValidationError = 'Expiry date cannot be in the past';
    }

    setState(() {
      _dateError = dateValidationError;
    });

    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid || dateValidationError != null) return;

    final item = PantryItem(
      id: widget.existingItem?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      expiryDate: _selectedDate!,
      quantity: int.parse(_quantityController.text.trim()),
      unit: _selectedUnit,
      barcode: _barcodeController.text.trim().isEmpty
          ? null
          : _barcodeController.text.trim(),
    );

    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Item' : 'Add Item'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _barcodeController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Barcode (optional)',
                        hintText: 'e.g. 3017624010701',
                        border: const OutlineInputBorder(),
                        errorText: _barcodeMessage,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLookingUp ? null : _lookupBarcode,
                      child: _isLookingUp
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Look up'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                maxLength: 40,
                decoration: const InputDecoration(
                  labelText: 'Item Name *',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  final text = val?.trim() ?? '';
                  if (text.isEmpty) return 'Name is required';
                  if (text.length > 40) return 'Maximum 40 characters';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Expiry Date *',
                    border: const OutlineInputBorder(),
                    errorText: _dateError,
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _selectedDate == null
                        ? 'Select a date'
                        : _formatDate(_selectedDate!),
                    style: TextStyle(
                      color: _selectedDate == null ? Colors.grey : Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantity *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) {
                        final text = val?.trim() ?? '';
                        if (text.isEmpty) return 'Quantity is required';
                        final parsed = int.tryParse(text);
                        if (parsed == null || parsed <= 0) {
                          return 'Enter a whole number > 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: DropdownButtonFormField<String>(
                      value: _selectedUnit,
                      decoration: const InputDecoration(
                        labelText: 'Unit *',
                        border: OutlineInputBorder(),
                      ),
                      items: _units
                          .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedUnit = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Save', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
