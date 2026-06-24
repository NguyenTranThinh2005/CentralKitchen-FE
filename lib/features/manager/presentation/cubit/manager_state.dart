import 'package:central_kitchen_fe/models/product.dart';

abstract class ManagerState {
  const ManagerState();
}

class ManagerInitial extends ManagerState {
  const ManagerInitial();
}

class ManagerLoading extends ManagerState {
  const ManagerLoading();
}

class ManagerLoaded extends ManagerState {
  final List<Product> catalog;
  final Map<String, int> inventory;
  final Map<String, dynamic> report;

  const ManagerLoaded({
    required this.catalog,
    required this.inventory,
    required this.report,
  });
}

class ManagerError extends ManagerState {
  final String message;
  const ManagerError(this.message);
}
