import 'dart:ui';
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
  
  // Catalog filter state
  String _searchQuery = '';
  String _selectedCategory = 'Tất cả';
  final TextEditingController _searchController = TextEditingController();

  // Inventory filter state
  String _inventorySearchQuery = '';
  String _inventorySelectedCategory = 'Tất cả';
  final TextEditingController _inventorySearchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _inventorySearchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthCubit>().state;
    if (authState is Authenticated && authState.user.role == UserRole.manager) {
      context.read<ManagerCubit>().loadManagerData();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Truy cập bị từ chối: Chỉ Quản lý mới được truy cập trang này!')),
        );
        context.read<AuthCubit>().logout();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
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
                    const Icon(Icons.admin_panel_settings_rounded, color: Color(0xFF34C759), size: 18),
                    const SizedBox(width: 6),
                  ],
                  const Text(
                    'QUẢN TRỊ VIÊN',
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
                'Operation Manager Dashboard',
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
                  child: Icon(Icons.admin_panel_settings_rounded, color: Color(0xFF34C759), size: 28),
                ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Color(0xFF34C759)),
              tooltip: 'Làm mới',
              onPressed: () {
                context.read<ManagerCubit>().loadManagerData();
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
            child: BlocBuilder<ManagerCubit, ManagerState>(
              builder: (context, state) {
                if (state is ManagerLoading) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF34C759)));
                } else if (state is ManagerError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            'Lỗi kết nối quản lý: ${state.message}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => context.read<ManagerCubit>().loadManagerData(),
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
                return const Center(child: Text('Đang khởi tạo...', style: TextStyle(color: Colors.black54)));
              },
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            height: 64,
            margin: const EdgeInsets.only(left: 24, right: 24, bottom: 20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.5), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNavItem(0, Icons.analytics_outlined, Icons.analytics_rounded, 'Báo cáo'),
                    _buildNavItem(1, Icons.warehouse_outlined, Icons.warehouse_rounded, 'Kho hàng'),
                    _buildNavItem(2, Icons.assignment_outlined, Icons.assignment_rounded, 'Danh mục'),
                  ],
                ),
              ),
            ),
          ),
        ),
        floatingActionButton: _currentIndex == 2
            ? Container(
                margin: const EdgeInsets.only(bottom: 80), // Offset from floating nav bar
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF34C759), Color(0xFF00E676)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF34C759).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: FloatingActionButton(
                  onPressed: () => _showProductDialog(context),
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  highlightElevation: 0,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.add_rounded, size: 28),
                ),
              )
            : null,
      );
    } catch (e, stack) {
      debugPrint('=== MANAGER DASHBOARD BUILD ERROR: $e');
      debugPrint(stack.toString());
      return Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'LỖI THIẾT KẾ GIAO DIỆN (RENDER ERROR):',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Text(
                  e.toString(),
                  style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 16),
                const Text(
                  'STACK TRACE:',
                  style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  stack.toString(),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: Colors.black87),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  Widget _buildNavItem(int index, IconData outlineIcon, IconData filledIcon, String label) {
    final isSelected = _currentIndex == index;
    final activeColor = const Color(0xFF34C759);
    return InkWell(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? filledIcon : outlineIcon,
              color: isSelected ? activeColor : Colors.black54,
              size: 20,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: activeColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ================= TAB 1: REPORTS =================
  Widget _buildReportsTab(Map<String, dynamic> report) {
    final revenue = (report['totalRevenue'] as num?)?.toDouble() ?? 0.0;
    final total = report['totalOrders'] as int? ?? 0;
    
    int completed = report['completedOrders'] as int? ?? 0;
    int active = report['activeOrders'] as int? ?? 0;
    int cancelled = report['cancelledOrders'] as int? ?? 0;
    
    final statusMap = report['ordersByStatus'] ?? report['OrdersByStatus'];
    if (statusMap is Map) {
      completed = (statusMap['received'] ?? statusMap['Received'] ?? statusMap['completed'] ?? statusMap['Completed'] ?? 0) as int;
      cancelled = (statusMap['cancelled'] ?? statusMap['Cancelled'] ?? 0) as int;
      final pending = (statusMap['pending'] ?? statusMap['Pending'] ?? 0) as int;
      final processing = (statusMap['processing'] ?? statusMap['Processing'] ?? statusMap['inproduction'] ?? statusMap['InProduction'] ?? 0) as int;
      final shipped = (statusMap['shipped'] ?? statusMap['Shipped'] ?? 0) as int;
      active = pending + processing + shipped;
    }
    
    int lowStock = report['lowStockItems'] as int? ?? 0;
    final lowStockList = report['lowStockProducts'] ?? report['LowStockProducts'];
    if (lowStockList is List) {
      lowStock = lowStockList.length;
    }

    final now = DateTime.now();
    final greetingText = now.hour < 12 
        ? 'Chào buổi sáng, Quản lý! ☀️' 
        : (now.hour < 18 ? 'Chào buổi chiều, Quản lý! ☕' : 'Chào buổi tối, Quản lý! 🌙');
    final formattedDate = "Thứ ${now.weekday == 7 ? 'Chủ Nhật' : now.weekday + 1}, ngày ${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting & Date Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greetingText,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formattedDate,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black45,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black.withOpacity(0.04)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 8,
                    )
                  ],
                ),
                child: const Icon(
                  Icons.calendar_today_rounded,
                  color: Color(0xFF34C759),
                  size: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Total Revenue Card with custom chart
          _buildRevenueCard(revenue),
          const SizedBox(height: 20),

          const Text(
            'CHỈ SỐ VẬN HÀNH',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 11,
              color: Colors.black45,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),

          // Grid Metrics
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _buildMetricCard('Tổng đơn đến', '$total', Icons.receipt_long_rounded, Colors.blue),
              _buildMetricCard('Đã nhận hàng', '$completed', Icons.check_circle_rounded, Colors.green),
              _buildMetricCard('Đang xử lý', '$active', Icons.pending_actions_rounded, Colors.amber),
              _buildMetricCard('Đã hủy bỏ', '$cancelled', Icons.cancel_rounded, Colors.redAccent),
            ],
          ),

          // Alert warning for low stock
          if (lowStock > 0) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0), // Orange light
                border: Border.all(color: Colors.orange.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Cảnh báo tồn kho bếp!',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: Colors.orange,
                            fontSize: 13,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Có $lowStock sản phẩm sắp hết hàng (< 15 đơn vị). Vui lòng RESTOCK kho Bếp trung tâm.',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRevenueCard(double revenue) {
    // Generate sales points for painter
    final points = [20000.0, 45000.0, 35000.0, 75000.0, 50000.0, revenue];

    return Container(
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F9B0F), // Rich Emerald Green
            Color(0xFF004D00), // Dark Forest Green
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF34C759).withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Background Bezier Chart
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 100,
              child: CustomPaint(
                painter: BezierChartPainter(
                  points: points,
                  lineColor: Colors.white.withOpacity(0.4),
                  fillColor: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'DOANH SỐ ĐÃ GIAO NHẬN',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white70,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.monetization_on_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${revenue.toStringAsFixed(0)}đ',
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                          shadows: [
                            Shadow(
                              color: Colors.black26,
                              offset: Offset(0, 2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 10),
                            SizedBox(width: 2),
                            Text(
                              '+12.4%',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Doanh thu thực tế cập nhật theo thời gian thực',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white60,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String val, IconData icon, Color color) {
    String desc = '';
    switch (title) {
      case 'Tổng đơn đến':
        desc = 'Yêu cầu từ Cửa hàng';
        break;
      case 'Đã nhận hàng':
        desc = 'Giao hàng thành công';
        break;
      case 'Đang xử lý':
        desc = 'Chờ chế biến/vận chuyển';
        break;
      case 'Đã hủy bỏ':
        desc = 'Đơn bị từ chối/hủy';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.04), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withOpacity(0.15), width: 1),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              Text(
                val,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF0F172A), letterSpacing: 0.5),
              ),
            ],
          ),
          const Spacer(),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Color(0xFF0F172A), fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            desc,
            style: const TextStyle(fontSize: 10, color: Colors.black45, fontWeight: FontWeight.w500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ================= TAB 2: INVENTORY =================
  Widget _buildSummaryItem(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.12), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 14),
                Text(
                  value,
                  style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w900),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 10, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryCategoryChip(String category) {
    final isSelected = _inventorySelectedCategory == category;
    final activeColor = const Color(0xFF34C759);
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            _inventorySelectedCategory = category;
          });
        },
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? activeColor : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? activeColor : Colors.black.withOpacity(0.04),
              width: 1,
            ),
          ),
          child: Text(
            category,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF475569),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInventoryTab(Map<String, int> inventory, List<Product> catalog) {
    final totalItems = catalog.length;
    final lowStockItems = catalog.where((p) => (inventory[p.id] ?? 0) < 15).length;
    final warningItems = catalog.where((p) => (inventory[p.id] ?? 0) >= 15 && (inventory[p.id] ?? 0) < 30).length;

    // Filter catalog for inventory list
    final filteredCatalog = catalog.where((product) {
      final matchesSearch = product.name.toLowerCase().contains(_inventorySearchQuery.toLowerCase()) ||
          product.description.toLowerCase().contains(_inventorySearchQuery.toLowerCase());
      
      if (_inventorySelectedCategory == 'Tất cả') {
        return matchesSearch;
      }
      
      final category = _getProductCategory(product);
      return matchesSearch && category == _inventorySelectedCategory;
    }).toList();

    return Column(
      children: [
        // Header Inventory Summary
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: Colors.white,
          child: Row(
            children: [
              _buildSummaryItem('Tổng sản phẩm', '$totalItems', Colors.blue, Icons.inventory_2_rounded),
              const SizedBox(width: 12),
              _buildSummaryItem('Cần Restock', '$lowStockItems', Colors.redAccent, Icons.warning_amber_rounded),
              const SizedBox(width: 12),
              _buildSummaryItem('Cảnh báo thấp', '$warningItems', Colors.orangeAccent, Icons.trending_down_rounded),
            ],
          ),
        ),
        Divider(color: Colors.black.withOpacity(0.04), height: 1, thickness: 1),

        // Search & Filter Header for Inventory
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              TextField(
                controller: _inventorySearchController,
                onChanged: (val) {
                  setState(() {
                    _inventorySearchQuery = val;
                  });
                },
                style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Tìm tồn kho nguyên liệu...',
                  hintStyle: const TextStyle(color: Colors.black38, fontSize: 13),
                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.black45, size: 20),
                  suffixIcon: _inventorySearchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, color: Colors.black45, size: 20),
                          onPressed: () {
                            _inventorySearchController.clear();
                            setState(() {
                              _inventorySearchQuery = '';
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFFF1F5F9),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF34C759), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildInventoryCategoryChip('Tất cả'),
                    const SizedBox(width: 8),
                    _buildInventoryCategoryChip('Món ăn'),
                    const SizedBox(width: 8),
                    _buildInventoryCategoryChip('Đồ uống'),
                  ],
                ),
              ),
            ],
          ),
        ),
        Divider(color: Colors.black.withOpacity(0.04), height: 1, thickness: 1),

        Expanded(
          child: filteredCatalog.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.warehouse_rounded, size: 48, color: Colors.black26),
                      const SizedBox(height: 12),
                      const Text(
                        'Không tìm thấy nguyên liệu tồn kho',
                        style: TextStyle(color: Colors.black45, fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 90),
                  itemCount: filteredCatalog.length,
                  itemBuilder: (context, index) {
                    final product = filteredCatalog[index];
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
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.black.withOpacity(0.04), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.01),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Left vertical status stripe
                            Container(
                              width: 5,
                              decoration: BoxDecoration(
                                color: qtyColor,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  bottomLeft: Radius.circular(16),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        // Product Avatar consistent with Catalog tab
                                        _buildProductAvatar(product),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                product.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w900, 
                                                  fontSize: 15, 
                                                  color: Color(0xFF0F172A),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: qtyColor.withOpacity(0.08),
                                                  borderRadius: BorderRadius.circular(8),
                                                  border: Border.all(color: qtyColor.withOpacity(0.15), width: 1),
                                                ),
                                                child: Text(
                                                  qtyStatus.toUpperCase(),
                                                  style: TextStyle(
                                                    color: qtyColor, 
                                                    fontSize: 9, 
                                                    fontWeight: FontWeight.w900, 
                                                    letterSpacing: 0.5,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        RichText(
                                          text: TextSpan(
                                            text: 'Tồn kho Bếp: ',
                                            style: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w500),
                                            children: [
                                              TextSpan(
                                                text: '$qty',
                                                style: TextStyle(color: qtyColor, fontWeight: FontWeight.w900, fontSize: 15),
                                              ),
                                              const TextSpan(
                                                text: ' đơn vị',
                                                style: TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w500),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            onTap: () => _showRestockDialog(context, product.id, qty),
                                            borderRadius: BorderRadius.circular(10),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF34C759).withOpacity(0.08),
                                                borderRadius: BorderRadius.circular(10),
                                                border: Border.all(color: const Color(0xFF34C759).withOpacity(0.15)),
                                              ),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.add_business_rounded, size: 14, color: Color(0xFF34C759)),
                                                  SizedBox(width: 6),
                                                  Text(
                                                    'Nhập kho',
                                                    style: TextStyle(color: Color(0xFF34C759), fontSize: 11, fontWeight: FontWeight.w900),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    // Progress bar with percentage number
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(6),
                                            child: LinearProgressIndicator(
                                              value: (qty / 100).clamp(0.0, 1.0),
                                              backgroundColor: Colors.black.withOpacity(0.04),
                                              valueColor: AlwaysStoppedAnimation<Color>(qtyColor),
                                              minHeight: 8,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          '${(qty).clamp(0, 100)}%',
                                          style: TextStyle(
                                            color: qtyColor,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showRestockDialog(BuildContext pageContext, String productId, int currentQty) {
    final controller = TextEditingController(text: '50');
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.add_business_rounded, color: Color(0xFF34C759)),
              SizedBox(width: 10),
              Text('Nhập Tồn Kho Bếp', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Vui lòng nhập số lượng nguyên liệu bổ sung thêm:', style: TextStyle(color: Colors.black87, fontSize: 13)),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Color(0xFF0F172A)),
                decoration: InputDecoration(
                  labelText: 'Số lượng Restock',
                  labelStyle: const TextStyle(color: Colors.black54),
                  filled: true,
                  fillColor: const Color(0xFFF1F5F9),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.black.withAlpha(12)),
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
              child: const Text('Đóng', style: TextStyle(color: Colors.black45, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () {
                final input = int.tryParse(controller.text);
                if (input == null || input <= 0) {
                  return;
                }
                Navigator.of(dialogContext).pop();
                pageContext.read<ManagerCubit>().updateInventory(productId, currentQty + input, 15);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF34C759),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Xác nhận Nhập', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  String _getProductCategory(Product product) {
    final nameLower = product.name.toLowerCase();
    final descLower = product.description.toLowerCase();
    if (nameLower.contains('trà') || 
        nameLower.contains('cà phê') || 
        nameLower.contains('sữa') || 
        nameLower.contains('nước') || 
        descLower.contains('trà') || 
        descLower.contains('uống')) {
      return 'Đồ uống';
    }
    return 'Món ăn';
  }

  IconData _getProductIcon(Product product) {
    final category = _getProductCategory(product);
    if (category == 'Đồ uống') {
      if (product.name.toLowerCase().contains('cà phê') || product.name.toLowerCase().contains('cafe')) {
        return Icons.local_cafe_rounded;
      }
      return Icons.local_drink_rounded;
    }
    return Icons.restaurant_menu_rounded;
  }

  Widget _buildProductAvatar(Product product) {
    final category = _getProductCategory(product);
    final isDrink = category == 'Đồ uống';
    final gradientColors = isDrink
        ? [const Color(0xFF00BCD4), const Color(0xFF009688)]
        : [const Color(0xFFFFB74D), const Color(0xFFFF8A65)];
    final icon = _getProductIcon(product);

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          icon,
          color: Colors.white,
          size: 22,
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    final isSelected = _selectedCategory == category;
    final activeColor = const Color(0xFF34C759);
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedCategory = category;
          });
        },
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? activeColor : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? activeColor : Colors.black.withOpacity(0.04),
              width: 1,
            ),
          ),
          child: Text(
            category,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF475569),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // ================= TAB 3: CATALOG =================
  Widget _buildCatalogTab(List<Product> catalog) {
    final filteredCatalog = catalog.where((product) {
      final matchesSearch = product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.description.toLowerCase().contains(_searchQuery.toLowerCase());
      if (_selectedCategory == 'Tất cả') {
        return matchesSearch;
      }
      final category = _getProductCategory(product);
      return matchesSearch && category == _selectedCategory;
    }).toList();

    return Column(
      children: [
        // Search & Filter Header
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
                style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Tìm kiếm sản phẩm...',
                  hintStyle: const TextStyle(color: Colors.black38, fontSize: 13),
                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.black45, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, color: Colors.black45, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFFF1F5F9),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF34C759), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildCategoryChip('Tất cả'),
                    const SizedBox(width: 8),
                    _buildCategoryChip('Món ăn'),
                    const SizedBox(width: 8),
                    _buildCategoryChip('Đồ uống'),
                  ],
                ),
              ),
            ],
          ),
        ),
        Divider(color: Colors.black.withOpacity(0.04), height: 1, thickness: 1),
        Expanded(
          child: filteredCatalog.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.search_off_rounded, size: 48, color: Colors.black26),
                      const SizedBox(height: 12),
                      const Text(
                        'Không tìm thấy sản phẩm phù hợp',
                        style: TextStyle(color: Colors.black45, fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 90),
                  itemCount: filteredCatalog.length,
                  itemBuilder: (context, index) {
                    final product = filteredCatalog[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.black.withOpacity(0.04), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.01),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          _buildProductAvatar(product),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF0F172A)),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  product.description,
                                  style: const TextStyle(color: Colors.black54, fontSize: 12, height: 1.3),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Text(
                                      '${product.price.toStringAsFixed(0)}đ',
                                      style: const TextStyle(color: Color(0xFF34C759), fontWeight: FontWeight.w900, fontSize: 14),
                                    ),
                                    const SizedBox(width: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: product.isAvailable ? Colors.green.withOpacity(0.08) : Colors.redAccent.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: product.isAvailable ? Colors.green.withOpacity(0.2) : Colors.redAccent.withOpacity(0.2),
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        product.isAvailable ? 'ĐANG BÁN' : 'TẠM NGƯNG',
                                        style: TextStyle(
                                          color: product.isAvailable ? Colors.green : Colors.redAccent,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w900,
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
                          Column(
                            children: [
                              Transform.scale(
                                scale: 0.85,
                                child: Switch(
                                  value: product.isAvailable,
                                  activeThumbColor: const Color(0xFF34C759),
                                  activeTrackColor: const Color(0xFF34C759).withOpacity(0.24),
                                  onChanged: (val) {
                                    context.read<ManagerCubit>().toggleProductAvailability(product);
                                  },
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.mode_edit_outline_outlined, color: Colors.blueGrey, size: 18),
                                    onPressed: () => _showProductDialog(context, product: product),
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(8),
                                    tooltip: 'Sửa',
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
                                    onPressed: () => _showDeleteConfirmationDialog(context, product.id, product.name),
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(8),
                                    tooltip: 'Xóa',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showProductDialog(BuildContext pageContext, {Product? product}) {
    final isEdit = product != null;
    final idController = TextEditingController(text: product?.id ?? "p_${DateTime.now().millisecondsSinceEpoch.toString().substring(10)}");
    final nameController = TextEditingController(text: product?.name ?? '');
    final descController = TextEditingController(text: product?.description ?? '');
    final priceController = TextEditingController(text: product != null ? product.price.toStringAsFixed(0) : '');
    bool isAvailable = product?.isAvailable ?? true;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Row(
                children: [
                  Icon(isEdit ? Icons.edit_note_rounded : Icons.add_circle_outline_rounded, color: const Color(0xFF34C759)),
                  const SizedBox(width: 10),
                  Text(
                    isEdit ? 'Chỉnh Sửa Mặt Hàng' : 'Thêm Mặt Hàng Mới',
                    style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 18),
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
                        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                        decoration: _buildInputDecoration('Mã Sản phẩm (Unique ID)'),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: nameController,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                      decoration: _buildInputDecoration('Tên món ăn / sản phẩm'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                      decoration: _buildInputDecoration('Mô tả chi tiết sản phẩm'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
                      decoration: _buildInputDecoration('Giá cung cấp (đ)'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Kích hoạt bán:', style: TextStyle(color: Color(0xFF0F172A), fontSize: 14, fontWeight: FontWeight.bold)),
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
                  child: const Text('Hủy', style: TextStyle(color: Colors.black45, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final desc = descController.text.trim();
                    final price = double.tryParse(priceController.text.trim()) ?? 0.0;
                    
                    if (name.isEmpty || price <= 0) {
                      ScaffoldMessenger.of(pageContext).showSnackBar(
                        const SnackBar(content: Text('Vui lòng điền đúng tên và giá sản phẩm!')),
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
                    );

                    if (isEdit) {
                      pageContext.read<ManagerCubit>().updateProduct(newProduct);
                    } else {
                      pageContext.read<ManagerCubit>().addProduct(newProduct);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF34C759),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(isEdit ? 'Cập Nhật' : 'Tạo mới', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmationDialog(BuildContext pageContext, String productId, String productName) {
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
              Text('Xóa Mặt Hàng', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(
            'Bạn có chắc chắn muốn xóa mặt hàng "$productName" khỏi danh mục hệ thống? Thao tác này không thể hoàn tác.',
            style: const TextStyle(color: Colors.black87, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Hủy', style: TextStyle(color: Colors.black45, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                pageContext.read<ManagerCubit>().deleteProduct(productId);
                ScaffoldMessenger.of(pageContext).showSnackBar(
                  SnackBar(
                    content: Text('Đã xóa mặt hàng $productName'),
                    backgroundColor: Colors.red[800],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Xác nhận Xóa', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  InputDecoration _buildInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.black54, fontSize: 13),
      filled: true,
      fillColor: const Color(0xFFF1F5F9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.black.withAlpha(12)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF34C759)),
      ),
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

class BezierChartPainter extends CustomPainter {
  final List<double> points;
  final Color lineColor;
  final Color fillColor;

  BezierChartPainter({
    required this.points,
    required this.lineColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final double maxVal = points.reduce((a, b) => a > b ? a : b);
    final double minVal = points.reduce((a, b) => a < b ? a : b);
    final double range = maxVal - minVal == 0 ? 1.0 : maxVal - minVal;

    final double widthStep = size.width / (points.length - 1);

    final Path path = Path();
    final List<Offset> offsetPoints = [];

    for (int i = 0; i < points.length; i++) {
      final double x = i * widthStep;
      final double normalizedY = (points[i] - minVal) / range;
      final double y = size.height - (normalizedY * (size.height - 20) + 10);
      offsetPoints.add(Offset(x, y));
    }

    path.moveTo(offsetPoints[0].dx, offsetPoints[0].dy);

    for (int i = 0; i < offsetPoints.length - 1; i++) {
      final p0 = offsetPoints[i];
      final p1 = offsetPoints[i + 1];
      final controlPoint1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final controlPoint2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      path.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        p1.dx,
        p1.dy,
      );
    }

    final Paint linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Path fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    final Paint fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant BezierChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor;
  }
}
