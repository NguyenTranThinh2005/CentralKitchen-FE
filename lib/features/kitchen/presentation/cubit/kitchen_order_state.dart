import 'package:central_kitchen_fe/models/order.dart';

abstract class KitchenOrderState {
  const KitchenOrderState();
}

class KitchenOrderInitial extends KitchenOrderState {
  const KitchenOrderInitial();
}

class KitchenOrderLoading extends KitchenOrderState {
  const KitchenOrderLoading();
}

class KitchenOrderLoaded extends KitchenOrderState {
  final List<Order> orders;
  const KitchenOrderLoaded(this.orders);
}

class KitchenOrderError extends KitchenOrderState {
  final String message;
  const KitchenOrderError(this.message);
}
