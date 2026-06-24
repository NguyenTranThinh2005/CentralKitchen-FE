import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:central_kitchen_fe/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:central_kitchen_fe/models/user.dart';
import 'package:central_kitchen_fe/features/store/presentation/pages/store_dashboard_page.dart';
import 'package:central_kitchen_fe/features/kitchen/presentation/pages/kitchen_dashboard_page.dart';
import 'package:central_kitchen_fe/features/manager/presentation/pages/manager_dashboard_page.dart';

class HomePage extends StatefulWidget {
  final User user;
  final bool justLoggedIn;

  const HomePage({
    super.key,
    required this.user,
    this.justLoggedIn = false,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    if (widget.justLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showSuccessDialog();
      });
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF34C759).withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF34C759),
                  size: 56,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Đăng Nhập Thành Công!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Chào mừng ${widget.user.name} quay trở lại hệ thống.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E5FF),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text(
                  'BẮT ĐẦU VẬN HÀNH',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Slate 900
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.restaurant_menu_rounded, color: Color(0xFF00E5FF), size: 28),
            SizedBox(width: 12),
            Text(
              'BẾP TRUNG TÂM F&B',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                letterSpacing: 1.2,
                color: Colors.white,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E293B), // Slate 800
        elevation: 0,
        actions: [
          _buildUserBadge(user),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: 'Đăng xuất',
            onPressed: () {
              _showLogoutDialog(context);
            },
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.5,
            colors: [
              Color(0xFF1E1E38), // Deep purple tint
              Color(0xFF0F172A), // Slate 900
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(context),
              const SizedBox(height: 32),
              const Text(
                'PHÂN HỆ HỆ THỐNG',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: Colors.white54,
                ),
              ),
              const SizedBox(height: 16),
              _buildModulesGrid(context),
              const SizedBox(height: 48),
              _buildSystemStatusSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserBadge(User user) {
    Color badgeColor;
    String badgeText;

    switch (user.role) {
      case UserRole.manager:
        badgeColor = const Color(0xFF34C759); // Green
        badgeText = 'Quản Lý';
        break;
      case UserRole.kitchenStaff:
        badgeColor = const Color(0xFF007AFF); // Blue
        badgeText = 'Bếp Trung Tâm';
        break;
      case UserRole.storeStaff:
        badgeColor = const Color(0xFFFFB300); // Amber
        badgeText = 'Cửa Hàng';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.15),
        border: Border.all(color: badgeColor.withOpacity(0.4), width: 1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: badgeColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            badgeText,
            style: TextStyle(
              color: badgeColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1E293B), // Slate 800
            Color(0xFF0F172A), // Slate 900
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withOpacity(0.05), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: const Color(0xFF00E5FF).withOpacity(0.1),
            child: const Icon(
              Icons.person_rounded,
              color: Color(0xFF00E5FF),
              size: 40,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Chào mừng quay lại,',
                  style: TextStyle(color: Colors.white60, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.user.name.isNotEmpty ? widget.user.name : 'Nhân viên hệ thống',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.user.email,
                  style: const TextStyle(color: Colors.white38, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModulesGrid(BuildContext context) {
    final bool isManager = widget.user.role == UserRole.manager;
    final bool isKitchen = widget.user.role == UserRole.kitchenStaff;
    final bool isStore = widget.user.role == UserRole.storeStaff;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final int crossAxisCount = width > 900 ? 3 : (width > 600 ? 2 : 1);
        
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          childAspectRatio: 1.15,
          children: [
            _buildModuleCard(
              context: context,
              title: 'QUẢN LÝ VẬN HÀNH',
              subtitle: 'Quản lý thực đơn, kho hàng, nhà cung cấp và thống kê báo cáo toàn hệ thống.',
              icon: Icons.admin_panel_settings_rounded,
              color: const Color(0xFF34C759),
              isEnabled: isManager,
              targetPage: const ManagerDashboardPage(),
            ),
            _buildModuleCard(
              context: context,
              title: 'BẾP TRUNG TÂM',
              subtitle: 'Tiếp nhận yêu cầu nguyên liệu từ cửa hàng, chế biến, đóng gói và điều phối vận chuyển.',
              icon: Icons.soup_kitchen_rounded,
              color: const Color(0xFF007AFF),
              isEnabled: isManager || isKitchen,
              targetPage: const KitchenDashboardPage(),
            ),
            _buildModuleCard(
              context: context,
              title: 'CỬA HÀNG NHƯỢNG QUYỀN',
              subtitle: 'Tạo đơn đặt hàng nguyên liệu gửi lên bếp trung tâm, bán hàng và quản lý kho tại chỗ.',
              icon: Icons.storefront_rounded,
              color: const Color(0xFFFFB300),
              isEnabled: isManager || isStore,
              targetPage: const StoreDashboardPage(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildModuleCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isEnabled,
    required Widget targetPage,
  }) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isEnabled 
              ? color.withOpacity(0.2) 
              : Colors.white.withOpacity(0.03),
          width: 1,
        ),
      ),
      color: isEnabled 
          ? const Color(0xFF1E293B) // Slate 800
          : const Color(0xFF1E293B).withOpacity(0.4), // Locked style
      elevation: isEnabled ? 4 : 0,
      child: InkWell(
        onTap: isEnabled
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => targetPage),
                );
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isEnabled 
                          ? color.withOpacity(0.12) 
                          : Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      icon,
                      color: isEnabled ? color : Colors.white24,
                      size: 32,
                    ),
                  ),
                  if (!isEnabled)
                    const Icon(
                      Icons.lock_outline_rounded,
                      color: Colors.white24,
                      size: 20,
                    )
                  else
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: color.withOpacity(0.8),
                      size: 20,
                    ),
                ],
              ),
              const Spacer(),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: isEnabled ? Colors.white : Colors.white30,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: isEnabled ? Colors.white60 : Colors.white24,
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSystemStatusSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.03), width: 1),
      ),
      child: const Row(
        children: [
          Icon(Icons.wifi_rounded, color: Color(0xFF34C759), size: 20),
          SizedBox(width: 12),
          Text(
            'Hệ thống trực tuyến (Demo Mode Active)',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          Spacer(),
          Text(
            'v1.0.0',
            style: TextStyle(
              color: Colors.white24,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Đăng xuất',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Bạn có chắc chắn muốn đăng xuất khỏi hệ thống Bếp Trung Tâm F&B không?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Hủy', style: TextStyle(color: Colors.white54)),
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
