import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart' hide Order;
import 'package:central_kitchen_fe/features/kitchen/domain/repositories/kitchen_repository.dart';
import 'package:central_kitchen_fe/core/theme/order_status_colors.dart';
import 'kitchen_order_state.dart';

@injectable
class KitchenOrderCubit extends Cubit<KitchenOrderState> {
  final KitchenRepository _kitchenRepository;

  KitchenOrderCubit(this._kitchenRepository) : super(const KitchenOrderInitial());

  /// Loads incoming orders for the kitchen.
  Future<void> fetchOrders() async {
    emit(const KitchenOrderLoading());
    try {
      final orders = await _kitchenRepository.getIncomingOrders();
      emit(KitchenOrderLoaded(orders));
    } catch (e) {
      emit(KitchenOrderError(e.toString()));
    }
  }

  /// Updates status of an order and fetches updated list.
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    emit(const KitchenOrderLoading());
    try {
      await _kitchenRepository.updateOrderStatus(orderId, status);
      await fetchOrders();
    } catch (e) {
      emit(KitchenOrderError(e.toString()));
    }
  }

  /// Cancels an order with a reason and updates list.
  Future<void> cancelOrder(String orderId, String reason) async {
    emit(const KitchenOrderLoading());
    try {
      await _kitchenRepository.cancelOrder(orderId, reason);
      await fetchOrders();
    } catch (e) {
      emit(KitchenOrderError(e.toString()));
    }
  }
}
