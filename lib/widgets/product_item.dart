import 'package:crud_project/models/product_model.dart';
import 'package:crud_project/screens/update_product_screen.dart';
import 'package:crud_project/utils/urls.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

class ProductItem extends StatefulWidget {
  const ProductItem({
    super.key,
    required this.product,
    required this.refreshProductList,
  });

  final ProductModel product;
  final VoidCallback refreshProductList;

  @override
  State<ProductItem> createState() => _ProductItemState();
}

class _ProductItemState extends State<ProductItem> {
  bool _deleteInProgress = false;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Image.network(
        widget.product.image,
        width: 40,
        errorBuilder: (_, __, ___) => const Icon(Icons.error_outline, size: 40),
      ),
      title: Text(widget.product.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Code: ${widget.product.code}'),
          Row(
            spacing: 16,
            children: [
              Text('Quantity: ${widget.product.quantity}'),
              Text('Unit Price: ${widget.product.unitPrice}'),
            ],
          ),
        ],
      ),
      trailing: Visibility(
        visible: _deleteInProgress == false,
        replacement: const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        child: PopupMenuButton<ProductOptions>(
          itemBuilder: (ctx) => const [
            PopupMenuItem(value: ProductOptions.update, child: Text('Update')),
            PopupMenuItem(value: ProductOptions.delete, child: Text('Delete')),
          ],
          onSelected: (ProductOptions selectedOption) {
            if (selectedOption == ProductOptions.delete) {
              _deleteProduct();
            } else if (selectedOption == ProductOptions.update) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      UpdateProductScreen(product: widget.product),
                ),
              ).then((value) {
                if (value == true) {
                  widget.refreshProductList();
                }
              });
            }
          },
        ),
      ),
    );
  }

  Future<void> _deleteProduct() async {
    _deleteInProgress = true;
    setState(() {});

    Uri uri = Uri.parse(Urls.deleteProductsUrl(widget.product.id));
    Response response = await get(uri);

    if (response.statusCode == 200) {
      widget.refreshProductList();
    }
    _deleteInProgress = false;
    setState(() {});
  }
}

enum ProductOptions { update, delete }
