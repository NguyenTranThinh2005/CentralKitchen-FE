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
      backgroundColor: const Color(0xFFF8FAFC), // Slate 50
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (Navigator.canPop(context)) ...[
                  const Icon(Icons.soup_kitchen_rounded, color: Color(0xFF007AFF), size: 18),
                  const SizedBox(width: 6),
                ],
                const Text(
                  'BẾP TRUNG TÂM',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    letterSpacing: 1.2,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
            const Text(
              'Central Kitchen Dashboard',
              style: TextStyle(fontSize: 11, color: Colors.black45, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        shape: Border(
          bottom: BorderSide(color: Colors.black.withOpacity(0.04), width: 1),
        ),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 20),
                onPressed: () => Navigator.of(context).pop(),
              )
            : const Padding(
                padding: EdgeInsets.only(left: 16.0),
                child: Icon(Icons.soup_kitchen_rounded, color: Color(0xFF007AFF), size: 28),
              ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF007AFF)),
            tooltip: 'Làm mới',
            onPressed: () {
              context.read<KitchenOrderCubit>().fetchOrders();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: 'Đăng xuất',
            onPressed: () {
              _showLogoutDialog(context);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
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
                                  backgroundColor: Colors.black.withOpacity(0.06),
                                  foregroundColor: Colors.black87,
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
                              Icon(Icons.soup_kitchen_outlined, color: Colors.black.withOpacity(0.1), size: 64),
                              const SizedBox(height: 16),
                              Text(
                                'Không có đơn hàng nào cần làm!',
                                style: TextStyle(color: Colors.black38, fontSize: 15, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        );
                      }
                      return RefreshIndicator(
                        color: const Color(0xFF007AFF),
                        backgroundColor: Colors.white,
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
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9), // Slate 100
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(child: _buildFilterButton('Active', 'Chờ xử lý', Icons.hourglass_top_rounded)),
            Expanded(child: _buildFilterButton('Shipping', 'Đang giao', Icons.local_shipping_rounded)),
            Expanded(child: _buildFilterButton('History', 'Lịch sử', Icons.history_rounded)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton(String type, String title, IconData icon) {
    final isSelected = _selectedFilter == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = type;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? const Color(0xFF007AFF) : Colors.black45,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? const Color(0xFF0F172A) : Colors.black54,
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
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
          o.status == OrderStatus.pending ||
          o.status == OrderStatus.accepted ||
          o.status == OrderStatus.processing).toList();
    } else if (_selectedFilter == 'Shipping') {
      return roleFilteredOrders.where((o) => o.status == OrderStatus.shipping).toList();
    } else {
      return roleFilteredOrders.where((o) =>
          o.status == OrderStatus.received ||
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.04), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 12,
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF007AFF).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.receipt_long_rounded,
                      color: Color(0xFF007AFF),
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Đơn Hàng #${order.id.toUpperCase()}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      color: Color(0xFF0F172A),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.08),
                  border: Border.all(color: statusColor.withOpacity(0.2), width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.status.displayName.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 9,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Order metadata
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time_filled_rounded, size: 12, color: Colors.black45),
                    const SizedBox(width: 4),
                    Text(
                      formattedDate,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.store_rounded, size: 12, color: Colors.black45),
                    const SizedBox(width: 4),
                    Text(
                      order.storeId.replaceAll('store_', '').replaceAll('_', ' ').toUpperCase(),
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(color: Colors.black.withOpacity(0.06), height: 28, thickness: 1),

          // Items List
          const Text(
            'DANH SÁCH MÓN CẦN CHẾ BIẾN',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: Colors.black45,
              fontSize: 9,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          ...order.items.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC), // Slate 50
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1), // Slate 200
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A), // Slate 900
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${item.quantity}x',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item.product.name,
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (item.note != null && item.note!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0), // Orange light
                        border: Border.all(color: Colors.orange.withOpacity(0.2)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.sticky_note_2_rounded, color: Colors.orange, size: 14),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Ghi chú: ${item.note!}',
                              style: const TextStyle(
                                color: Colors.orange,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
          Divider(color: Colors.black.withOpacity(0.06), height: 28, thickness: 1),

          // Operations Actions
          _buildActionButtons(order),
        ],
      ),
    );
  }

  Widget _buildActionButtons(Order order) {
    if (order.status == OrderStatus.received) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9), // Light green
          border: Border.all(color: const Color(0xFFC8E6C9)),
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
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE), // Light red
          border: Border.all(color: const Color(0xFFFFCDD2)),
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
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9), // Light grey
          border: Border.all(color: const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          children: [
            Icon(Icons.local_shipping_rounded, color: Colors.blueAccent, size: 16),
            SizedBox(width: 8),
            Text(
              'Đơn hàng đang giao đến Cửa hàng...',
              style: TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.bold),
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
            side: BorderSide(color: Colors.redAccent.withOpacity(0.5), width: 1.5),
            foregroundColor: Colors.redAccent,
            backgroundColor: Colors.redAccent.withOpacity(0.02),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          child: const Text(
            'HỦY ĐƠN',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5),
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
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF007AFF).withOpacity(0.24),
                  blurRadius: 10,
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
                if (order.status == OrderStatus.pending) {
                  context.read<KitchenOrderCubit>().updateOrderStatus(order.id, OrderStatus.accepted);
                } else if (order.status == OrderStatus.accepted) {
                  context.read<KitchenOrderCubit>().updateOrderStatus(order.id, OrderStatus.processing);
                } else if (order.status == OrderStatus.processing) {
                  context.read<KitchenOrderCubit>().updateOrderStatus(order.id, OrderStatus.shipping);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    order.status == OrderStatus.pending
                        ? Icons.receipt_long_rounded
                        : order.status == OrderStatus.accepted
                            ? Icons.restaurant_rounded
                            : Icons.local_shipping_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    order.status == OrderStatus.pending
                        ? 'TIẾP NHẬN ĐƠN'
                        : order.status == OrderStatus.accepted
                            ? 'BẮT ĐẦU CHẾ BIẾN'
                            : 'HOÀN TẤT & XUẤT KHO',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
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
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
              SizedBox(width: 10),
              Text('Hủy Đơn Hàng', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lý do hủy đơn này là gì? Nhân viên cửa hàng sẽ thấy được lý do này.',
                style: TextStyle(color: Colors.black87, fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Nhập lý do hủy...',
                  hintStyle: const TextStyle(color: Colors.black38),
                  filled: true,
                  fillColor: const Color(0xFFF1F5F9),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.black.withAlpha(12)),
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
              child: const Text('Đóng', style: TextStyle(color: Colors.black45, fontWeight: FontWeight.bold)),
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

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Đăng xuất',
            style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Bạn có chắc chắn muốn đăng xuất khỏi hệ thống Bếp Trung Tâm F&B không?',
            style: TextStyle(color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Hủy', style: TextStyle(color: Colors.black45)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                context.read<AuthCubit>().logout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Đăng xuất'),
            ),
          ],
        );
      },
    );
  }
}
