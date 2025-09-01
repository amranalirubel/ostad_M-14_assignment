import 'dart:convert';
import 'package:crud_project/models/product_model.dart';
import 'package:crud_project/utils/urls.dart';
import 'package:crud_project/widgets/snackbar_message.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

class UpdateProductScreen extends StatefulWidget {
  final ProductModel product;
  const UpdateProductScreen({super.key, required this.product});

  @override
  State<UpdateProductScreen> createState() => _UpdateProductScreenState();
}

class _UpdateProductScreenState extends State<UpdateProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameTEController;
  late TextEditingController _codeTEController;
  late TextEditingController _priceTEController;
  late TextEditingController _quantityTEController;
  late TextEditingController _imageUrlTEController;
  bool _updateInProgress = false;

  @override
  void initState() {
    super.initState();
    _nameTEController = TextEditingController(text: widget.product.name);
    _codeTEController = TextEditingController(
      text: widget.product.code.toString(),
    );
    _priceTEController = TextEditingController(
      text: widget.product.unitPrice.toString(),
    );
    _quantityTEController = TextEditingController(
      text: widget.product.quantity.toString(),
    );
    _imageUrlTEController = TextEditingController(text: widget.product.image);
  }

  Future<void> _onUpdate() async {
    if (_formKey.currentState!.validate() == false) return;

    _updateInProgress = true;
    setState(() {});

    int totalPrice =
        int.parse(_priceTEController.text) *
        int.parse(_quantityTEController.text);

    Uri uri = Uri.parse("${Urls.baseUrl}/UpdateProduct/${widget.product.id}");
    Response response = await post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "ProductName": _nameTEController.text.trim(),
        "ProductCode": int.parse(_codeTEController.text.trim()),
        "Img": _imageUrlTEController.text.trim(),
        "Qty": int.parse(_quantityTEController.text.trim()),
        "UnitPrice": int.parse(_priceTEController.text.trim()),
        "TotalPrice": totalPrice,
      }),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded['status'] == 'success') {
        showSnackBarMessage(context, "Product Updated Successfully");
        Navigator.pop(context, true);
      } else {
        showSnackBarMessage(context, decoded['data']);
      }
    }
    _updateInProgress = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Update Product")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameTEController,
                decoration: const InputDecoration(labelText: "Product Name"),
              ),
              TextFormField(
                controller: _codeTEController,
                decoration: const InputDecoration(labelText: "Product Code"),
              ),
              TextFormField(
                controller: _quantityTEController,
                decoration: const InputDecoration(labelText: "Quantity"),
              ),
              TextFormField(
                controller: _priceTEController,
                decoration: const InputDecoration(labelText: "Unit Price"),
              ),
              TextFormField(
                controller: _imageUrlTEController,
                decoration: const InputDecoration(labelText: "Image URL"),
              ),
              const SizedBox(height: 16),
              _updateInProgress
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _onUpdate,
                      child: const Text("Update"),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
