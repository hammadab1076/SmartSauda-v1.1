import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/firestore_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  final FirestoreDataSource _dataSource;

  ProductRepositoryImpl(this._dataSource);

  @override
  Future<List<ProductEntity>> getProducts() async {
    return await _dataSource.getProducts();
  }

  @override
  Future<ProductEntity?> getProductByBarcode(String barcode) async {
    return await _dataSource.getProductByBarcode(barcode);
  }
}
