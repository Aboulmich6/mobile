import 'dart:convert';
import 'package:http/http.dart' as http;

class BarcodeResult {
  final String? productName;
  final String? errorMessage;

  BarcodeResult({this.productName, this.errorMessage});
}

class BarcodeService {
  static Future<BarcodeResult> lookup(String barcode) async {
    final cleanCode = barcode.trim();
    if (cleanCode.isEmpty) {
      return BarcodeResult(errorMessage: 'Product not found');
    }

    final uri = Uri.parse(
      'https://world.openfoodfacts.org/api/v2/product/$cleanCode.json?fields=product_name',
    );

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode == 404) {
        return BarcodeResult(errorMessage: 'Product not found');
      }
      if (response.statusCode != 200) {
        return BarcodeResult(errorMessage: 'No connection, try again');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final status = data['status'];
      final product = data['product'] as Map<String, dynamic>?;
      final rawName = product?['product_name']?.toString().trim() ?? '';

      if (status == 0 || rawName.isEmpty) {
        return BarcodeResult(errorMessage: 'Product not found');
      }

      final truncatedName =
          rawName.length > 40 ? rawName.substring(0, 40) : rawName;
      return BarcodeResult(productName: truncatedName);
    } catch (_) {
      return BarcodeResult(errorMessage: 'No connection, try again');
    }
  }
}
