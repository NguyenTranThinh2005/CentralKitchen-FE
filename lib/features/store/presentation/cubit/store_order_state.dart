import 'package:central_kitchen_fe/models/order.dart';

abstract class StoreOrderState {
  const StoreOrderState();
}

class StoreOrderInitial extends StoreOrderState {
  const StoreOrderInitial();
}

class StoreOrderLoading extends StoreOrderState {
  const StoreOrderLoading();
}

class StoreOrderLoaded extends StoreOrderState {
  final List<Order> orders;
  const StoreOrderLoaded(this.orders);
}

class StoreOrderCreateSuccess extends StoreOrderState {
  final Order order;
  const StoreOrderCreateSuccess(this.order);
}

class StoreOrderError extends StoreOrderState {
  final String message;
  const StoreOrderError(this.message);
}
