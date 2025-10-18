import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:smd_assignment_1_k224251/presentation/providers/product_provider.dart';
import 'package:smd_assignment_1_k224251/presentation/screens/product_detail_screen.dart';

import '../widgets/product_grid_item.dart';
import '../widgets/search_bar.dart';
import '../widgets/category_filter_dropdown.dart';
import '../widgets/sort_dropdown.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Store'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            ProductSearchBar(
              value: productProvider.searchQuery,
              onChanged: (val) => productProvider.updateSearchQuery(val),
            ),
            const SizedBox(height: 12),

            CategoryFilterDropdown(
              categories: productProvider.availableCategories,
              selectedCategory: productProvider.selectedCategory,
              onChanged: (val) {
                if (val != null) {
                  productProvider.updateCategory(val);
                }
              },
            ),
            const SizedBox(height: 12),

            SortDropdown(
              options: productProvider.sortOptions,
              selectedOption: productProvider.sortOption,
              onChanged: (val) {
                if (val != null) {
                  productProvider.updateSortOption(val);
                }
              },
            ),
            const SizedBox(height: 12),

            Expanded(
              child: Builder(
                builder: (_) {
                  if (productProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (productProvider.error != null) {
                    return Center(
                      child: Text(
                        'Error: ${productProvider.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  final products = productProvider.filteredProducts;

                  if (products.isEmpty) {
                    return const Center(child: Text('No products found.'));
                  }

                  return GridView.builder(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 250,   // Max tile width (responsive)
                      childAspectRatio: 0.65,    // Adjust height/width
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return ProductGridItem(
                        product: product,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ProductDetailScreen(product: product),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
