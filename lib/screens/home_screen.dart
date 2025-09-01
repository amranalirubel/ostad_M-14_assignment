import 'dart:convert';
import 'package:crud_project/models/product_model.dart';
import 'package:crud_project/screens/add_new_product_screen.dart';
import 'package:crud_project/utils/urls.dart';
import 'package:crud_project/widgets/product_item.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _getProductsInProgress = false;
  List<ProductModel> _productList = [];

  @override
  void initState() {
    super.initState();
    _getProducts();
  }

  Future<void> _getProducts() async {
    _getProductsInProgress = true;
    setState(() {});

    Uri uri = Uri.parse(Urls.getProductsUrl);
    Response response = await get(uri);

    if (response.statusCode == 200) {
      final decodedJson = jsonDecode(response.body);
      if (decodedJson['status'] == 'success') {
        _productList.clear();
        for (var p in decodedJson['data']) {
          _productList.add(ProductModel.fromJson(p));
        }
      }
    }
    _getProductsInProgress = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product List')),
      body: _getProductsInProgress
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _productList.length,
              itemBuilder: (context, index) {
                return ProductItem(
                  product: _productList[index],
                  refreshProductList: _getProducts,
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddNewProductScreen()),
          );
          _getProducts(); // Refresh list after adding new
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
