import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:central_kitchen_fe/features/manager/presentation/cubit/manager_cubit.dart';
import 'package:central_kitchen_fe/features/manager/presentation/cubit/manager_state.dart';
import 'package:central_kitchen_fe/models/product.dart';
import 'package:central_kitchen_fe/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:central_kitchen_fe/features/auth/presentation/cubit/auth_state.dart';
import 'package:central_kitchen_fe/models/user.dart';

class ManagerDashboardPage extends StatefulWidget {
  const ManagerDashboardPage({super.key});

  @override
  State<ManagerDashboardPage> createState() => _ManagerDashboardPageState();
}

class _ManagerDashboardPageState extends State<ManagerDashboardPage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthCubit>().state;
    if (authState is Authenticated && authState.user.role == UserRole.manager) {
      context.read<ManagerCubit>().loadManagerData();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Truy cập bị từ chối: Chỉ Quản lý mới được truy cập trang này!',
            ),
          ),
        );
        context.read<AuthCubit>().logout();
      });
    }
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
              'QUẢN TRỊ VIÊN',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                letterSpacing: 1.2,
                color: Colors.white,
              ),
            ),
            Text(
              'Operation Manager Dashboard',
              style: TextStyle(fontSize: 11, color: Colors.white60),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1E293B), // Slate 800
        elevation: 0,
        leading: const Padding(
          padding: EdgeInsets.only(left: 16.0),
          child: Icon(
            Icons.admin_panel_settings_rounded,
            color: Color(0xFF34C759),
            size: 28,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              context.read<ManagerCubit>().loadManagerData();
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
      body: BlocBuilder<ManagerCubit, ManagerState>(
        builder: (context, state) {
          if (state is ManagerLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF34C759)),
            );
          } else if (state is ManagerError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.redAccent,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Lỗi kết nối quản lý: ${state.message}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () =>
                          context.read<ManagerCubit>().loadManagerData(),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Thử lại'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white12,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          } else if (state is ManagerLoaded) {
            return IndexedStack(
              index: _currentIndex,
              children: [
                _buildReportsTab(state.report),
                _buildInventoryTab(state.inventory, state.catalog),
                _buildCatalogTab(state.catalog),
              ],
            );
          }
          return const Center(child: Text('Đang khởi tạo...'));
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: const Color(0xFF0B0F19),
        selectedItemColor: const Color(0xFF34C759),
        unselectedItemColor: Colors.white54,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            activeIcon: Icon(Icons.analytics_rounded),
            label: 'Báo cáo',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.warehouse_outlined),
            activeIcon: Icon(Icons.warehouse_rounded),
            label: 'Kho hàng',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment_rounded),
            label: 'Danh mục',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 2
          ? Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF34C759), Color(0xFF00E676)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF34C759).withAlpha(80),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: FloatingActionButton(
                onPressed: () => _showProductDialog(context),
                backgroundColor: Colors.transparent,
                elevation: 0,
                highlightElevation: 0,
                foregroundColor: Colors.black,
                child: const Icon(Icons.add_rounded, size: 28),
              ),
            )
          : null,
    );
  }

  // ================= TAB 1: REPORTS =================
  Widget _buildReportsTab(Map<String, dynamic> report) {
    final revenue = report['totalRevenue'] as double? ?? 0.0;
    final total = report['totalOrders'] as int? ?? 0;
    final completed = report['completedOrders'] as int? ?? 0;
    final active = report['activeOrders'] as int? ?? 0;
    final cancelled = report['cancelledOrders'] as int? ?? 0;
    final lowStock = report['lowStockItems'] as int? ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'THỐNG KÊ HOẠT ĐỘNG HÔM NAY',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13,
              color: Colors.white70,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),

          // Total Revenue Card with Gradient Background
          _buildRevenueCard(revenue),
          const SizedBox(height: 20),

          // Grid Metrics
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.35,
            children: [
              _buildMetricCard(
                'Tổng đơn đến',
                '$total',
                Icons.receipt_long_rounded,
                Colors.blue,
              ),
              _buildMetricCard(
                'Đã nhận hàng',
                '$completed',
                Icons.check_circle_rounded,
                Colors.green,
              ),
              _buildMetricCard(
                'Đang xử lý',
                '$active',
                Icons.pending_actions_rounded,
                Colors.amber,
              ),
              _buildMetricCard(
                'Đã hủy bỏ',
                '$cancelled',
                Icons.cancel_rounded,
                Colors.redAccent,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Alert warning for low stock
          if (lowStock > 0)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.redAccent.withAlpha(15),
                border: Border.all(color: Colors.redAccent.withAlpha(100)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withAlpha(30),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.redAccent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Cảnh báo tồn kho bếp!',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.redAccent,
                            fontSize: 13,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Có $lowStock sản phẩm sắp hết hàng (< 15 đơn vị). Vui lòng RESTOCK kho Bếp trung tâm.',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRevenueCard(double revenue) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
        ),
        border: Border.all(color: Colors.white.withAlpha(15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DOANH SỐ ĐÃ GIAO NHẬN',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white54,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(
                Icons.monetization_on_rounded,
                color: Color(0xFF34C759),
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${revenue.toStringAsFixed(0)}đ',
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: Color(0xFF34C759),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Chỉ ghi nhận từ các đơn hàng đã ký xác nhận Received',
            style: TextStyle(
              fontSize: 11,
              color: Colors.white38,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    String title,
    String val,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B), // Slate 800
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withAlpha(10)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              Text(
                val,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ================= TAB 2: INVENTORY =================
  Widget _buildInventoryTab(Map<String, int> inventory, List<Product> catalog) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: catalog.length,
      itemBuilder: (context, index) {
        final product = catalog[index];
        final qty = inventory[product.id] ?? 0;

        Color qtyColor = Colors.green;
        String qtyStatus = 'Đầy đủ';
        if (qty < 15) {
          qtyColor = Colors.redAccent;
          qtyStatus = 'Hết hàng!';
        } else if (qty < 30) {
          qtyColor = Colors.orangeAccent;
          qtyStatus = 'Cảnh báo thấp';
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withAlpha(12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: qtyColor.withAlpha(25),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: qtyColor.withAlpha(100)),
                    ),
                    child: Text(
                      qtyStatus.toUpperCase(),
                      style: TextStyle(
                        color: qtyColor,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      text: 'Tồn kho Bếp: ',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                      ),
                      children: [
                        TextSpan(
                          text: '$qty',
                          style: TextStyle(
                            color: qtyColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const TextSpan(
                          text: ' đơn vị',
                          style: TextStyle(color: Colors.white60, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _showRestockDialog(product.id, qty),
                    icon: const Icon(
                      Icons.add_business_rounded,
                      size: 16,
                      color: Color(0xFF34C759),
                    ),
                    label: const Text(
                      'Bổ sung',
                      style: TextStyle(
                        color: Color(0xFF34C759),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Beautiful thick progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (qty / 100).clamp(0.0, 1.0),
                  backgroundColor: Colors.black26,
                  valueColor: AlwaysStoppedAnimation<Color>(qtyColor),
                  minHeight: 8,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRestockDialog(String productId, int currentQty) {
    final controller = TextEditingController(text: '50');
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.add_business_rounded, color: Color(0xFF34C759)),
              SizedBox(width: 10),
              Text(
                'Nhập Tồn Kho Bếp',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Vui lòng nhập số lượng nguyên liệu bổ sung thêm:',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Số lượng Restock',
                  labelStyle: const TextStyle(color: Colors.white60),
                  filled: true,
                  fillColor: Colors.black26,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.white12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF34C759)),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Đóng',
                style: TextStyle(
                  color: Colors.white60,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final input = int.tryParse(controller.text);
                if (input == null || input <= 0) {
                  return;
                }
                Navigator.of(dialogContext).pop();
                context.read<ManagerCubit>().updateInventory(
                  productId,
                  currentQty + input,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF34C759),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Xác nhận Nhập',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  // ================= TAB 3: CATALOG =================
  Widget _buildCatalogTab(List<Product> catalog) {
    return ListView.builder(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 90),
      itemCount: catalog.length,
      itemBuilder: (context, index) {
        final product = catalog[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withAlpha(12)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.description,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          '${product.price.toStringAsFixed(0)}đ',
                          style: const TextStyle(
                            color: Color(0xFF34C759),
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: product.isAvailable
                                ? Colors.green.withAlpha(20)
                                : Colors.red.withAlpha(20),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: product.isAvailable
                                  ? Colors.green.withAlpha(100)
                                  : Colors.red.withAlpha(100),
                            ),
                          ),
                          child: Text(
                            product.isAvailable ? 'ĐANG BÁN' : 'TẠM NGƯNG',
                            style: TextStyle(
                              color: product.isAvailable
                                  ? Colors.green
                                  : Colors.redAccent,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Custom styled toggle and edits
              Column(
                children: [
                  Switch(
                    value: product.isAvailable,
                    activeThumbColor: const Color(0xFF34C759),
                    activeTrackColor: const Color(0xFF34C759).withAlpha(100),
                    onChanged: (val) {
                      context.read<ManagerCubit>().toggleProductAvailability(
                        product,
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.mode_edit_outline_outlined,
                      color: Colors.white70,
                      size: 22,
                    ),
                    onPressed: () =>
                        _showProductDialog(context, product: product),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showProductDialog(BuildContext pageContext, {Product? product}) {
    final isEdit = product != null;
    final idController = TextEditingController(text: product?.id ?? '');
    final nameController = TextEditingController(text: product?.name ?? '');
    final descController = TextEditingController(
      text: product?.description ?? '',
    );
    final priceController = TextEditingController(
      text: product != null ? product.price.toStringAsFixed(0) : '',
    );
    bool isAvailable = product?.isAvailable ?? true;
    String selectedUnit = product?.unit ?? 'portion';
    int selectedCategory = product?.category ?? 0;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E293B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Row(
                children: [
                  Icon(
                    isEdit
                        ? Icons.edit_note_rounded
                        : Icons.add_circle_outline_rounded,
                    color: const Color(0xFF34C759),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isEdit ? 'Chỉnh Sửa Mặt Hàng' : 'Thêm Mặt Hàng Mới',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isEdit) ...[
                      TextField(
                        controller: idController,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        decoration: _buildInputDecoration(
                          'Mã Sản phẩm (Unique ID)',
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: nameController,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: _buildInputDecoration(
                        'Tên món ăn / sản phẩm',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: _buildInputDecoration(
                        'Mô tả chi tiết sản phẩm',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: _buildInputDecoration('Giá cung cấp (đ)'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kích hoạt bán:',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Switch(
                          value: isAvailable,
                          activeThumbColor: const Color(0xFF34C759),
                          onChanged: (val) {
                            setDialogState(() {
                              isAvailable = val;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text(
                    'Hủy',
                    style: TextStyle(
                      color: Colors.white60,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final desc = descController.text.trim();
                    final price =
                        double.tryParse(priceController.text.trim()) ?? 0.0;

                    if (name.isEmpty || price <= 0) {
                      ScaffoldMessenger.of(pageContext).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Vui lòng điền đúng tên và giá sản phẩm!',
                          ),
                        ),
                      );
                      return;
                    }
                    Navigator.of(dialogContext).pop();

                    final newProduct = Product(
                      id: idController.text.trim(),
                      name: name,
                      description: desc,
                      price: price,
                      imageUrl: product?.imageUrl ?? '',
                      isAvailable: isAvailable,
                      unit: selectedUnit,
                      category: selectedCategory,
                    );

                    if (isEdit) {
                      pageContext.read<ManagerCubit>().updateProduct(
                        newProduct,
                      );
                    } else {
                      pageContext.read<ManagerCubit>().addProduct(newProduct);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF34C759),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    isEdit ? 'Cập Nhật' : 'Tạo mới',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  InputDecoration _buildInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white60, fontSize: 13),
      filled: true,
      fillColor: Colors.black26,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.white12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF34C759)),
      ),
    );
  }
}
