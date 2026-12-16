import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../cart/present/cart_cubit.dart';
import '../../../../products/domain/entities/product_entity.dart';

/// زر إضافة الطبق الحالي إلى سلة الطلبات.
class DishCartButton extends StatelessWidget {
  const DishCartButton({super.key, required this.product});

  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: 'أضف للسلة',
      onPressed: () {
        context.read<CartCubit>().addProduct(product);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('أُضيف الطبق إلى السلة')));
      },
      icon: const Icon(Icons.add_shopping_cart),
    );
  }
}
