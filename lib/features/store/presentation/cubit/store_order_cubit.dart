import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart' hide Order;
import 'package:central_kitchen_fe/features/store/domain/repositories/store_repository.dart';
import 'package:central_kitchen_fe/models/order.dart';
import 'store_order_state.dart';

@injectable
class StoreOrderCubit extends Cubit<StoreOrderState> {
  final StoreRepository _storeRepository;

  StoreOrderCubit(this._storeRepository) : super(const StoreOrderInitial());

  /// Fetches orders list from either the Mock or API repository, depending on active environment.
  Future<void> fetchOrders() async {
    emit(const StoreOrderLoading());
    try {
      final orders = await _storeRepository.getOrderList();
      emit(StoreOrderLoaded(orders));
    } catch (e) {
      emit(StoreOrderError(e.toString()));
    }
  }

  /// Places a new order.
  Future<void> createOrder(Order order) async {
    emit(const StoreOrderLoading());
    try {
      final createdOrder = await _storeRepository.createOrder(order);
      emit(StoreOrderCreateSuccess(createdOrder));
      // Refresh list
      await fetchOrders();
    } catch (e) {
      emit(StoreOrderError(e.toString()));
    }
  }

  /// Confirms that order is received.
  Future<void> confirmReceipt(String orderId) async {
    emit(const StoreOrderLoading());
    try {
      await _storeRepository.confirmReceipt(orderId);
      // Refresh list
      await fetchOrders();
    } catch (e) {
      emit(StoreOrderError(e.toString()));
    }
  }
}
