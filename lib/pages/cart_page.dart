import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import 'detail_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<Product> _cartProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadCart();
  }

  Future<void> _loadCart() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartIds = prefs.getStringList('cart') ?? [];
      final products = await Future.wait(
        cartIds.map((id) => ApiService.fetchProductById(int.parse(id))),
      );
      setState(() {
        _cartProducts = products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _removeFromCart(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final cartIds = prefs.getStringList('cart') ?? [];
    cartIds.remove(id.toString());
    await prefs.setStringList('cart', cartIds);
    _loadCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cartProducts.isEmpty
              ? const Center(child: Text('Keranjang kamu kosong'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _cartProducts.length,
                  itemBuilder: (context, index) {
                    final product = _cartProducts[index];
                    return Card(
                      child: ListTile(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DetailPage(product: product),
                            ),
                          );
                          _loadCart();
                        },
                        leading: Image.network(
                          product.thumbnail,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported),
                        ),
                        title: Text(product.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete,
                              color: Colors.red),
                          onPressed: () => _removeFromCart(product.id),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
