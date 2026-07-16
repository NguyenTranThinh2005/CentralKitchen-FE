import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:central_kitchen_fe/features/store/presentation/cubit/store_order_cubit.dart';
import 'package:central_kitchen_fe/features/store/presentation/cubit/store_order_state.dart';
import 'package:central_kitchen_fe/core/theme/order_status_colors.dart';
import 'package:central_kitchen_fe/models/order.dart';
import 'package:central_kitchen_fe/models/product.dart';
import 'package:central_kitchen_fe/features/store/domain/repositories/store_repository.dart';
import 'package:central_kitchen_fe/core/di/injection.dart';
import 'package:central_kitchen_fe/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:central_kitchen_fe/features/auth/presentation/cubit/auth_state.dart';
import 'package:central_kitchen_fe/models/user.dart';
import 'package:central_kitchen_fe/features/store/presentation/widgets/signature_dialog.dart';

class StoreDashboardPage extends StatefulWidget {
  const StoreDashboardPage({super.key});

  @override
  State<StoreDashboardPage> createState() => _StoreDashboardPageState();
}

class _StoreDashboardPageState extends State<StoreDashboardPage> {
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    context.read<StoreOrderCubit>().fetchOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Slate 50
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'CỬA HÀNG NHƯỢNG QUYỀN',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.2, color: Color(0xFF0F172A)),
            ),
            Text(
              'Franchise Store Dashboard',
              style: TextStyle(fontSize: 11, color: Colors.black54),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const Padding(
          padding: EdgeInsets.only(left: 16.0),
          child: Icon(Icons.storefront_rounded, color: Color(0xFFFFB300), size: 28),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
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
              // Filter Tabs (Custom Horizontal Scroll List)
              _buildFilterTabs(),
              
              // Orders List
              Expanded(
                child: BlocBuilder<StoreOrderCubit, StoreOrderState>(
                  builder: (context, state) {
                    if (state is StoreOrderLoading) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xFFFFB300)));
                    } else if (state is StoreOrderError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 48),
                              const SizedBox(height: 12),
                              Text(
                                'Không thể tải đơn hàng: ${state.message}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () => context.read<StoreOrderCubit>().fetchOrders(),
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
                    } else if (state is StoreOrderLoaded) {
                      final filteredOrders = _filterOrders(state.orders);
                      if (filteredOrders.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inventory_2_outlined, color: Colors.black.withOpacity(0.1), size: 64),
                              const SizedBox(height: 16),
                              Text(
                                'Không tìm thấy đơn hàng nào!',
                                style: TextStyle(color: Colors.black38, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        );
                      }
                      return RefreshIndicator(
                        color: const Color(0xFFFFB300),
                        backgroundColor: Colors.white,
                        onRefresh: () => context.read<StoreOrderCubit>().fetchOrders(),
                        child: ListView.builder(
                          padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 90),
                          itemCount: filteredOrders.length,
                          itemBuilder: (context, index) {
                            return _buildOrderCard(filteredOrders[index]);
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
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFF9100),
              Color(0xFFFFD600),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF9100).withAlpha(80),
              blurRadius: 16,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () => _openOrderBuilder(context),
          backgroundColor: Colors.transparent,
          elevation: 0,
          highlightElevation: 0,
          icon: const Icon(Icons.add_rounded, color: Colors.black, size: 24),
          label: const Text(
            'TẠO ĐƠN HÀNG',
            style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black, fontSize: 13, letterSpacing: 0.5),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    final filters = ['All', 'Pending', 'Accepted', 'Processing', 'Shipping', 'Received', 'Cancelled'];
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.black.withOpacity(0.05), width: 1),
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(
                filter == 'All' 
                    ? 'Tất cả' 
                    : filter == 'Pending' 
                        ? 'Chờ duyệt' 
                        : filter == 'Processing' 
                            ? 'Đang chế biến'
                            : filter == 'Accepted'
                                ? 'Đã tiếp nhận'
                                : filter == 'Shipping'
                                    ? 'Đang giao'
                                    : filter == 'Received'
                                        ? 'Hoàn thành'
                                        : 'Đã hủy',
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              selected: isSelected,
              selectedColor: const Color(0xFFFFB300),
              backgroundColor: Colors.black.withAlpha(12),
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedFilter = filter;
                  });
                }
              },
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              side: BorderSide(color: isSelected ? const Color(0xFFFFB300) : Colors.black.withAlpha(15)),
            ),
          );
        },
      ),
    );
  }

  List<Order> _filterOrders(List<Order> orders) {
    final authState = context.read<AuthCubit>().state;
    List<Order> roleFilteredOrders = orders;
    if (authState is Authenticated) {
      final user = authState.user;
      if (user.role == UserRole.storeStaff) {
        roleFilteredOrders = orders.where((order) => order.storeId == user.storeId).toList();
      }
    }

    if (_selectedFilter == 'All') return roleFilteredOrders;
    return roleFilteredOrders.where((order) {
      switch (_selectedFilter) {
        case 'Pending':
          return order.status == OrderStatus.pending;
        case 'Accepted':
          return order.status == OrderStatus.accepted;
        case 'Processing':
          return order.status == OrderStatus.processing;
        case 'Shipping':
          return order.status == OrderStatus.shipping;
        case 'Received':
          return order.status == OrderStatus.received;
        case 'Cancelled':
          return order.status == OrderStatus.cancelled;
        default:
          return true;
      }
    }).toList();
  }

  Widget _buildOrderCard(Order order) {
    final statusColor = order.status.color;
    final formattedDate = "${order.createdAt.hour.toString().padLeft(2, '0')}:${order.createdAt.minute.toString().padLeft(2, '0')} - ${order.createdAt.day.toString().padLeft(2, '0')}/${order.createdAt.month.toString().padLeft(2, '0')}/${order.createdAt.year}";
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withAlpha(12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 6,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: ExpansionTile(
        clipBehavior: Clip.antiAlias,
        shape: const Border(),
        iconColor: const Color(0xFF0F172A),
        collapsedIconColor: Colors.black54,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mã Đơn #${order.id.toUpperCase()}',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF0F172A), letterSpacing: 0.5),
                ),
                const SizedBox(height: 2),
                Text(
                  formattedDate,
                  style: const TextStyle(color: Colors.black54, fontSize: 10),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withAlpha(20),
                border: Border.all(color: statusColor.withAlpha(80)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                order.status.displayName.toUpperCase(),
                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 9, letterSpacing: 0.5),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: RichText(
            text: TextSpan(
              text: 'Tổng trị giá đơn: ',
              style: const TextStyle(color: Colors.black54, fontSize: 11),
              children: [
                TextSpan(
                  text: '${order.totalAmount.toStringAsFixed(0)}đ',
                  style: const TextStyle(color: Color(0xFFFFB300), fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        children: [
          const Divider(color: Colors.black12, height: 1),
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CHI TIẾT MÓN YÊU CẦU',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54, fontSize: 9, letterSpacing: 1),
                ),
                const SizedBox(height: 8),
                ...order.items.map((item) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.quantity}x ${item.product.name}',
                                style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                              if (item.note != null && item.note!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.sticky_note_2_outlined, color: Colors.orangeAccent, size: 10),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        item.note!,
                                        style: const TextStyle(color: Colors.orangeAccent, fontSize: 10, fontStyle: FontStyle.italic),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        Text(
                          '${(item.product.price * item.quantity).toStringAsFixed(0)}đ',
                          style: const TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                }),
                
                // Show confirm receipt action if order is shipping
                if (order.status == OrderStatus.shipping) ...[
                  const SizedBox(height: 14),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2E7D32).withAlpha(50),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    width: double.infinity,
                     child: ElevatedButton.icon(
                       onPressed: () {
                         final authState = context.read<AuthCubit>().state;
                         if (authState is Authenticated) {
                           final currentUser = authState.user;
                           if (currentUser.role != UserRole.storeStaff) {
                             ScaffoldMessenger.of(context).showSnackBar(
                               const SnackBar(content: Text('Chỉ nhân viên cửa hàng mới được xác nhận nhận hàng!')),
                             );
                             return;
                           }
                           if (currentUser.storeId != order.storeId) {
                             ScaffoldMessenger.of(context).showSnackBar(
                               const SnackBar(content: Text('Bạn không thuộc cửa hàng nhận đơn này!')),
                             );
                             return;
                           }
                           showDialog(
                             context: context,
                             barrierDismissible: false,
                             builder: (context) => const SignatureDialog(),
                           ).then((signatureBytes) {
                             if (signatureBytes != null) {
                               // Ký thành công, gọi API
                               context.read<StoreOrderCubit>().confirmReceipt(order.id);
                               ScaffoldMessenger.of(context).showSnackBar(
                                 const SnackBar(
                                   content: Text('Đã nhận hàng và lưu chữ ký thành công!'),
                                   backgroundColor: Colors.green,
                                 ),
                               );
                             }
                           });
                         } else {
                           ScaffoldMessenger.of(context).showSnackBar(
                             const SnackBar(content: Text('Vui lòng đăng nhập lại.')),
                           );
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
                       icon: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                       label: const Text(
                         'XÁC NHẬN ĐÃ NHẬN HÀNG',
                         style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Colors.white, letterSpacing: 0.5),
                       ),
                     ),
                  ),
                ],
              ],
            ),
          )
        ],
      ),
    );
  }

  void _openOrderBuilder(BuildContext pageContext) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.88,
          child: OrderBuilderSheet(
            onOrderPlaced: () {
              ScaffoldMessenger.of(pageContext).showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: Colors.white),
                      SizedBox(width: 12),
                      Text('Đặt hàng thành công! Đang chờ bếp duyệt.', style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  backgroundColor: Colors.green[700],
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
          ),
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

class OrderBuilderSheet extends StatefulWidget {
  final VoidCallback onOrderPlaced;
  const OrderBuilderSheet({super.key, required this.onOrderPlaced});

  @override
  State<OrderBuilderSheet> createState() => _OrderBuilderSheetState();
}

class _OrderBuilderSheetState extends State<OrderBuilderSheet> {
  final List<Product> _menu = [];
  final Map<String, int> _quantities = {};
  final Map<String, TextEditingController> _noteControllers = {};
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    try {
      final repo = getIt<StoreRepository>();
      final list = await repo.getMenuList();
      setState(() {
        _menu.addAll(list);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _noteControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  double _calculateTotal() {
    double total = 0.0;
    for (final p in _menu) {
      final qty = _quantities[p.id] ?? 0;
      total += p.price * qty;
    }
    return total;
  }

  void _incrementQty(String productId) {
    setState(() {
      _quantities[productId] = (_quantities[productId] ?? 0) + 1;
      if (!_noteControllers.containsKey(productId)) {
        _noteControllers[productId] = TextEditingController();
      }
    });
  }

  void _decrementQty(String productId) {
    setState(() {
      final cur = _quantities[productId] ?? 0;
      if (cur > 0) {
        _quantities[productId] = cur - 1;
      }
    });
  }

  void _submitOrder() {
    final orderItems = <OrderItem>[];
    for (final p in _menu) {
      final qty = _quantities[p.id] ?? 0;
      if (qty > 0) {
        orderItems.add(
          OrderItem(
            product: p,
            quantity: qty,
            note: _noteControllers[p.id]?.text,
          ),
        );
      }
    }

    if (orderItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Vui lòng chọn ít nhất một sản phẩm!', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.orange[800],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final authState = context.read<AuthCubit>().state;
    String storeId = "store_district_1";
    if (authState is Authenticated) {
      storeId = authState.user.storeId ?? "store_district_1";
    }

    final newOrder = Order(
      id: "ord_${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}",
      status: OrderStatus.pending,
      items: orderItems,
      storeId: storeId,
      kitchenId: "central_kitchen_1",
      createdAt: DateTime.now(),
    );

    context.read<StoreOrderCubit>().createOrder(newOrder);
    widget.onOrderPlaced();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Column(
          children: [
            // Handle bar
            const SizedBox(height: 12),
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            
            // Header
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                children: [
                  Icon(Icons.shopping_bag_outlined, color: Color(0xFFFFB300), size: 28),
                  SizedBox(width: 12),
                  Text(
                    'Tạo Đơn Hàng Mới',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F172A), letterSpacing: 0.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(color: Colors.black12, height: 1),
    
            // Product list
            Expanded(
              child: _buildMenuContent(),
            ),
    
            // Bottom panel
            const Divider(color: Colors.black12, height: 1),
            _buildBottomPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFFFFB300)));
    }
    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Text(
          'Lỗi tải danh mục: $_errorMessage',
          style: const TextStyle(color: Colors.redAccent),
        ),
      );
    }
    if (_menu.isEmpty) {
      return const Center(
        child: Text(
          'Không có sản phẩm khả dụng để đặt hàng.',
          style: TextStyle(color: Colors.black54),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: _menu.length,
      itemBuilder: (context, index) {
        final product = _menu[index];
        final qty = _quantities[product.id] ?? 0;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: qty > 0 ? const Color(0xFFFFB300).withAlpha(100) : Colors.black.withAlpha(15)),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product description & name
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          product.description,
                          style: const TextStyle(color: Colors.black54, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${product.price.toStringAsFixed(0)}đ',
                          style: const TextStyle(color: Color(0xFFFFB300), fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  
                  // Premium Stepper
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black.withAlpha(12)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _decrementQty(product.id),
                          icon: const Icon(Icons.remove, color: Colors.black54, size: 16),
                          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            '$qty',
                            style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _incrementQty(product.id),
                          icon: const Icon(Icons.add, color: Color(0xFFFFB300), size: 16),
                          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                        ),
                      ],
                    ),
                  )
                ],
              ),
              
              // Note field
              if (qty > 0) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _noteControllers[product.id],
                  style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Thêm yêu cầu/ghi chú sản phẩm...',
                    hintStyle: const TextStyle(color: Colors.black38, fontSize: 12),
                    prefixIcon: const Icon(Icons.edit_note_rounded, color: Colors.black38, size: 20),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.black.withAlpha(12)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFFFB300), width: 1),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomPanel() {
    final total = _calculateTotal();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      color: Colors.white,
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Tổng tiền đơn hàng', style: TextStyle(color: Colors.black54, fontSize: 11)),
                const SizedBox(height: 4),
                Text(
                  '${total.toStringAsFixed(0)}đ',
                  style: const TextStyle(color: Color(0xFFFFB300), fontWeight: FontWeight.w900, fontSize: 22),
                ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: LinearGradient(
                  colors: total > 0 
                      ? [const Color(0xFFFF9100), const Color(0xFFFFD600)]
                      : [Colors.grey[300]!, Colors.grey[200]!],
                ),
                boxShadow: total > 0 ? [
                  BoxShadow(
                    color: const Color(0xFFFF9100).withAlpha(50),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ] : [],
              ),
              child: ElevatedButton(
                onPressed: total > 0 ? _submitOrder : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'GỬI ĐƠN ĐẶT HÀNG',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    color: total > 0 ? Colors.black : Colors.black38,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
