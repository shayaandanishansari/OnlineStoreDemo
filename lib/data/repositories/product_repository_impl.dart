import 'package:smd_assignment_1_k224251/domain/entities/product.dart';
import 'package:smd_assignment_1_k224251/domain/repositories/product_repository.dart';
import '../services/api_service.dart';
import 'package:smd_assignment_1_k224251/data/model/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ApiService apiService;

  ProductRepositoryImpl(this.apiService);

  @override
  Future<List<Product>> getAllProducts() async {
    try {
      List<ProductModel> models = await apiService.fetchProducts();
      return models.map((model) => model.toEntity()).toList();
    } catch (e) {
      throw Exception('Error in ProductRepositoryImpl: $e');
    }
  }
}
