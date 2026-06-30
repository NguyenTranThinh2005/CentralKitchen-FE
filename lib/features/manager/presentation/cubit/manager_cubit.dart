import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:central_kitchen_fe/features/manager/domain/repositories/manager_repository.dart';
import 'package:central_kitchen_fe/models/product.dart';
import 'manager_state.dart';

@injectable
class ManagerCubit extends Cubit<ManagerState> {
  final ManagerRepository _managerRepository;

  ManagerCubit(this._managerRepository) : super(const ManagerInitial());

  /// Loads catalog list, inventory values, and daily metrics reports simultaneously.
  Future<void> loadManagerData() async {
    emit(const ManagerLoading());
    try {
      final catalog = await _managerRepository.getCatalog();
      final inventory = await _managerRepository.getInventory();
      
      Map<String, dynamic> report = {};
      try {
        report = await _managerRepository.getDailyReport();
      } catch (e) {
        // Ignore report load errors if user does not have permission (e.g. kitchen staff)
        print('ManagerCubit: Could not load daily report (likely unauthorized): $e');
      }
      
      emit(ManagerLoaded(
        catalog: catalog,
        inventory: inventory,
        report: report,
      ));
    } catch (e) {
      emit(ManagerError(e.toString()));
    }
  }

  /// Adds a new product to the catalog.
  Future<void> addProduct(Product product) async {
    try {
      await _managerRepository.addProduct(product);
      await loadManagerData();
    } catch (e) {
      emit(ManagerError(e.toString()));
    }
  }

  /// Updates an existing product's details.
  Future<void> updateProduct(Product product) async {
    try {
      await _managerRepository.updateProduct(product);
      await loadManagerData();
    } catch (e) {
      emit(ManagerError(e.toString()));
    }
  }

  /// Toggles availability of a product and refreshes data.
  Future<void> toggleProductAvailability(Product product) async {
    try {
      final updated = Product(
        id: product.id,
        name: product.name,
        description: product.description,
        price: product.price,
        imageUrl: product.imageUrl,
        isAvailable: !product.isAvailable,
      );
      await _managerRepository.updateProduct(updated);
      await loadManagerData();
    } catch (e) {
      emit(ManagerError(e.toString()));
    }
  }

  /// Deletes a product from the catalog.
  Future<void> deleteProduct(String productId) async {
    try {
      await _managerRepository.deleteProduct(productId);
      await loadManagerData();
    } catch (e) {
      emit(ManagerError(e.toString()));
    }
  }

  /// Updates inventory quantity for a product.
  Future<void> updateInventory(String productId, int quantity, int minQuantity) async {
    try {
      await _managerRepository.updateInventory(productId, quantity, minQuantity);
      await loadManagerData();
    } catch (e) {
      emit(ManagerError(e.toString()));
    }
  }
}
