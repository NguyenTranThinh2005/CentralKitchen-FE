import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:central_kitchen_fe/features/kitchen/presentation/cubit/kitchen_order_cubit.dart';
import 'package:central_kitchen_fe/features/kitchen/presentation/cubit/kitchen_order_state.dart';
import 'package:central_kitchen_fe/core/theme/order_status_colors.dart';
import 'package:central_kitchen_fe/models/order.dart';
import 'package:central_kitchen_fe/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:central_kitchen_fe/features/auth/presentation/cubit/auth_state.dart';
import 'package:central_kitchen_fe/models/user.dart';

class KitchenDashboardPage extends StatefulWidget {
  const KitchenDashboardPage({super.key});

  @override
  State<KitchenDashboardPage> createState() => _KitchenDashboardPageState();
}

class _KitchenDashboardPageState extends State<KitchenDashboardPage> {
  String _selectedFilter = 'Active';

  @override
  void initState() {
    super.initState();
    context.read<KitchenOrderCubit>().fetchOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Slate 900
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'BẾP TRUNG TÂM',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.2, color: Colors.white),
            ),
            Text(
              'Central Kitchen Dashboard',
              style: TextStyle(fontSize: 11, color: Colors.white60),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1E293B), // Slate 800
        elevation: 0,
        leading: const Padding(
          padding: EdgeInsets.only(left: 16.0),
          child: Icon(Icons.soup_kitchen_rounded, color: Color(0xFF007AFF), size: 28),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              context.read<KitchenOrderCubit>().fetchOrders();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white70),
            onPressed: () {
              context.read<AuthCubit>().logout();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs
          _buildFilterTabs(),

          // Orders List
          Expanded(
            child: BlocBuilder<KitchenOrderCubit, KitchenOrderState>(
              builder: (context, state) {
                if (state is KitchenOrderLoading) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF007AFF)));
                } else if (state is KitchenOrderError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            'Lỗi kết nối bếp: ${state.message}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => context.read<KitchenOrderCubit>().fetchOrders(),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Thử lại'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white12,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else if (state is KitchenOrderLoaded) {
                  final filteredOrders = _filterOrders(state.orders);
                  if (filteredOrders.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.soup_kitchen_outlined, color: Colors.white.withOpacity(0.15), size: 64),
                          const SizedBox(height: 16),
                          Text(
                            'Không có đơn hàng nào cần làm!',
                            style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    color: const Color(0xFF007AFF),
                    backgroundColor: const Color(0xFF1E293B),
                    onRefresh: () => context.read<KitchenOrderCubit>().fetchOrders(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) {
                        return _buildKitchenOrderCard(filteredOrders[index]);
                      },
                    ),
                  );
                }
                return const Center(child: Text('Đang khởi tạo...'));
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      color: const Color(0xFF0B0F19),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildFilterButton('Active', 'Chờ xử lý', Icons.hourglass_top_rounded),
          _buildFilterButton('Shipping', 'Đang giao', Icons.local_shipping_rounded),
          _buildFilterButton('History', 'Lịch sử', Icons.history_rounded),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String type, String title, IconData icon) {
    final isSelected = _selectedFilter == type;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = type;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF007AFF) : Colors.white.withAlpha(8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? const Color(0xFF007AFF) : Colors.white12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.black : Colors.white70,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.black : Colors.white70,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Order> _filterOrders(List<Order> orders) {
    final authState = context.read<AuthCubit>().state;
    List<Order> roleFilteredOrders = orders;
    if (authState is Authenticated) {
      final user = authState.user;
      if (user.role == UserRole.storeStaff) {
        roleFilteredOrders = orders.where((o) => o.storeId == user.storeId).toList();
      }
    }

    if (_selectedFilter == 'Active') {
      return roleFilteredOrders.where((o) =>
          o.status == OrderStatus.created ||
          o.status == OrderStatus.accepted ||
          o.status == OrderStatus.inProduction).toList();
    } else if (_selectedFilter == 'Shipping') {
      return roleFilteredOrders.where((o) => o.status == OrderStatus.shipping).toList();
    } else {
      return roleFilteredOrders.where((o) =>
          o.status == OrderStatus.completed ||
          o.status == OrderStatus.cancelled).toList();
    }
  }

  Widget _buildKitchenOrderCard(Order order) {
    final statusColor = order.status.color;
    final formattedDate = "${order.createdAt.hour.toString().padLeft(2, '0')}:${order.createdAt.minute.toString().padLeft(2, '0')} - ${order.createdAt.day.toString().padLeft(2, '0')}/${order.createdAt.month.toString().padLeft(2, '0')}";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B), // Slate 800
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(30),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order ID & Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Đơn Hàng #${order.id.toUpperCase()}',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.white, letterSpacing: 0.5),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(30),
                  border: Border.all(color: statusColor.withAlpha(120)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  order.status.displayName.toUpperCase(),
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          
          // Order metadata
          Row(
            children: [
              const Icon(Icons.access_time_filled_rounded, size: 14, color: Colors.white54),
              const SizedBox(width: 4),
              Text(
                formattedDate,
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
              const SizedBox(width: 18),
              const Icon(Icons.store_rounded, size: 14, color: Colors.white54),
              const SizedBox(width: 4),
              Text(
                order.storeId.replaceAll('store_', '').replaceAll('_', ' ').toUpperCase(),
                style: const TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 28),

          // Items List
          const Text(
            'DANH SÁCH MÓN CẦN CHẾ BIẾN',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white60, fontSize: 10, letterSpacing: 1),
          ),
          const SizedBox(height: 10),
          ...order.items.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item.quantity}x ${item.product.name}',
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        if (item.note != null && item.note!.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.sticky_note_2_outlined, color: Colors.orangeAccent, size: 12),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  item.note!,
                                  style: const TextStyle(color: Colors.orangeAccent, fontSize: 11, fontStyle: FontStyle.italic),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          const Divider(color: Colors.white12, height: 28),

          // Operations Actions
          _buildActionButtons(order),
        ],
      ),
    );
  }

  Widget _buildActionButtons(Order order) {
    if (order.status == OrderStatus.completed) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.green.withAlpha(15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.green, size: 16),
            SizedBox(width: 8),
            Text(
              'Giao hàng hoàn thành thành công',
              style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }
    if (order.status == OrderStatus.cancelled) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.redAccent.withAlpha(15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          children: [
            Icon(Icons.cancel_rounded, color: Colors.redAccent, size: 16),
            SizedBox(width: 8),
            Text(
              'Đơn đặt hàng đã hủy',
              style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }
    if (order.status == OrderStatus.shipping) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white12,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          children: [
            Icon(Icons.local_shipping_rounded, color: Colors.white60, size: 16),
            SizedBox(width: 8),
            Text(
              'Đơn hàng đang giao đến Cửa hàng...',
              style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        // Cancel Order Button
        OutlinedButton(
          onPressed: () => _showCancelDialog(order.id),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.redAccent),
            foregroundColor: Colors.redAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          child: const Text(
            'HỦY ĐƠN',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 0.5),
          ),
        ),
        const SizedBox(width: 12),
        
        // Primary Status Transition Button
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                colors: [Color(0xFF007AFF), Color(0xFF00C6FF)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF007AFF).withAlpha(50),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: ElevatedButton(
              onPressed: () {
                final authState = context.read<AuthCubit>().state;
                if (authState is Authenticated) {
                  if (authState.user.role != UserRole.kitchenStaff) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Chỉ nhân viên bếp trung tâm mới được chuyển trạng thái đơn hàng!')),
                    );
                    return;
                  }
                }
                if (order.status == OrderStatus.created) {
                  context.read<KitchenOrderCubit>().updateOrderStatus(order.id, OrderStatus.accepted);
                } else if (order.status == OrderStatus.accepted) {
                  context.read<KitchenOrderCubit>().updateOrderStatus(order.id, OrderStatus.inProduction);
                } else if (order.status == OrderStatus.inProduction) {
                  context.read<KitchenOrderCubit>().updateOrderStatus(order.id, OrderStatus.shipping);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                order.status == OrderStatus.created
                    ? 'TIẾP NHẬN ĐƠN'
                    : order.status == OrderStatus.accepted
                        ? 'BẮT ĐẦU CHẾ BIẾN'
                        : 'HOÀN TẤT & XUẤT KHO',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.black, letterSpacing: 0.5),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showCancelDialog(String orderId) {
    final authState = context.read<AuthCubit>().state;
    if (authState is Authenticated) {
      final user = authState.user;
      if (user.role != UserRole.kitchenStaff && user.role != UserRole.manager) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chỉ Quản lý hoặc Nhân viên Bếp mới có quyền hủy đơn!')),
        );
        return;
      }
    }
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
              SizedBox(width: 10),
              Text('Hủy Đơn Hàng', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lý do hủy đơn này là gì? Nhân viên cửa hàng sẽ thấy được lý do này.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Nhập lý do hủy...',
                  hintStyle: const TextStyle(color: Colors.white30),
                  filled: true,
                  fillColor: Colors.black26,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.white12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF007AFF)),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Đóng', style: TextStyle(color: Colors.white60, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vui lòng điền lý do hủy!')),
                  );
                  return;
                }
                Navigator.of(dialogContext).pop();
                context.read<KitchenOrderCubit>().cancelOrder(orderId, controller.text);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Xác nhận Hủy', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
