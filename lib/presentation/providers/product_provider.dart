import 'package:flutter/foundation.dart';
import '../../domain/entities/product.dart';
import '../../domain/use cases/get_products.dart';

class ProductProvider with ChangeNotifier {
  final GetProducts getProductsUseCase;

  ProductProvider({required this.getProductsUseCase});

  List<Product> _products = [];
  List<Product> get products => _products;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String _selectedCategory = 'All';
  String get selectedCategory => _selectedCategory;

  List<String> get availableCategories {
    final categories = _products.map((p) => p.category).toSet().toList();
    categories.sort();
    return ['All', ...categories];
  }

  String _sortOption = 'None';
  String get sortOption => _sortOption;

  final List<String> _sortOptions = [
    'None',
    'Price: Low to High',
    'Price: High to Low'
  ];
  List<String> get sortOptions => _sortOptions;

  Future<void> fetchProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await getProductsUseCase();
      _products = result;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void updateCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void updateSortOption(String option) {
    _sortOption = option;
    notifyListeners();
  }

  List<Product> get filteredProducts {
    var list = _products;

    if (_searchQuery.isNotEmpty) {
      list = list
          .where((p) =>
              p.title.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    if (_selectedCategory != 'All') {
      list = list.where((p) => p.category == _selectedCategory).toList();
    }

    if (_sortOption == 'Price: Low to High') {
      list.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sortOption == 'Price: High to Low') {
      list.sort((a, b) => b.price.compareTo(a.price));
    }

    return list;
  }
}
