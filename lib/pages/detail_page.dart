import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class DetailPage extends StatefulWidget {
  final Product product;
  const DetailPage({super.key, required this.product});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _inCart = false;

  @override
  void initState() {
    super.initState();
    _checkCart();
  }

  Future<void> _checkCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartIds = prefs.getStringList('cart') ?? [];
    setState(() => _inCart = cartIds.contains(widget.product.id.toString()));
  }

  Future<void> _toggleCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartIds = prefs.getStringList('cart') ?? [];
    final id = widget.product.id.toString();

    if (_inCart) {
      cartIds.remove(id);
    } else {
      cartIds.add(id);
    }

    await prefs.setStringList('cart', cartIds);
    setState(() => _inCart = !_inCart);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_inCart
            ? 'Ditambahkan ke keranjang'
            : 'Dihapus dari keranjang'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(title: Text(p.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.network(
                p.thumbnail,
                height: 240,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image_not_supported, size: 64),
              ),
            ),
            const SizedBox(height: 16),
            Text(p.title,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              '\$${p.price.toStringAsFixed(2)}',
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.star, size: 16, color: Colors.amber),
                const SizedBox(width: 4),
                Text('${p.rating}'),
                const SizedBox(width: 16),
                Text('Stok: ${p.stock}'),
                const SizedBox(width: 16),
                if (p.brand.isNotEmpty) Text('Brand: ${p.brand}'),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Deskripsi',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text(p.description),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _toggleCart,
                icon: Icon(_inCart
                    ? Icons.remove_shopping_cart
                    : Icons.add_shopping_cart),
                label:
                    Text(_inCart ? 'Remove from Cart' : 'Add to Cart'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _inCart ? Colors.red : Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
