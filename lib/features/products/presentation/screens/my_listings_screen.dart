import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gap/flutter_gap.dart';
import 'package:go_router/go_router.dart';
import 'package:souqna/core/constants/app_colors.dart';
import 'package:souqna/core/constants/app_text_styles.dart';
import 'package:souqna/core/router/app_router.dart';
import 'package:souqna/core/widgets/app_back_app_bar.dart';
import 'package:souqna/core/widgets/app_button.dart';
import 'package:souqna/features/products/cubit/my_products_cubit.dart';
import 'package:souqna/features/products/cubit/my_products_state.dart';
import 'package:souqna/features/products/cubit/products_cubit.dart';
import 'package:souqna/features/products/data/models/product_model.dart';
import 'package:souqna/features/products/presentation/widgets/empty_products_view.dart';
import 'package:souqna/features/products/presentation/widgets/products_list_view.dart';

class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({super.key});
  Future<void> _openForm(BuildContext context, {ProductModel? product}) async {
    final saved = await context.push<bool>(
      AppRouter.addEditProduct,
      extra: product,
    );
    debugPrint(
      'saved=$saved mounted=${context.mounted} isEdit=${product != null}',
    );

    if (saved != true || !context.mounted) return;
    context.read<MyProductsCubit>().fetchMyProducts();
    context.read<ProductsCubit>().fetchProducts();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Product saved successfully')));
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ProductModel product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('"${product.title}"will be removed permanently'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<MyProductsCubit>().deleteProduct(product.id);
    if (!context.mounted) return;
    context.read<ProductsCubit>().fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBackAppBar(
        title: 'My Listings',
        subtitle: 'Manage your listings',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: SizedBox(
                width: 36,
                height: 36,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.add, color: Colors.white, size: 16),
                    onPressed: () {
                      _openForm(context);
                      //context.push(AppRouter.addEditProduct);
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocConsumer<MyProductsCubit, MyProductsState>(
          listener: (context, state) {
            if (state is MyProductsDeleteFailed) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is MyProductsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is MyProductsEmpty) {
              return EmptyProductsView(onAddProduct: () => _openForm(context));
            }
            if (state is MyProductsError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(state.message, style: AppTextStyles.caption),
                      Gap(16),
                      AppButton(
                        label: 'Retry',
                        onPressed: () =>
                            context.read<MyProductsCubit>().fetchMyProducts(),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (state is MyProductsLoaded) {
              return Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${state.products.length}  listings',
                      style: AppTextStyles.caption,
                    ),
                    Expanded(
                      child: ProductsListView(
                        products: state.products,
                        onEdit: (product) =>
                            _openForm(context, product: product),
                        //  context.push(
                        //   AppRouter.addEditProduct,
                        //   extra: product,
                        // ),
                        onDelete: (product) => _confirmDelete(context, product),
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
