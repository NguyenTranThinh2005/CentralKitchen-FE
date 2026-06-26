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
          backgroundColor: Colors.white,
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
                  color: Color(0xFF0F172A),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Chào mừng ${widget.user.name} quay trở lại hệ thống.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00ACC1),
                  foregroundColor: Colors.white,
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
      backgroundColor: const Color(0xFFF8FAFC), // Slate 50
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.restaurant_menu_rounded, color: Color(0xFF00ACC1), size: 28),
            SizedBox(width: 12),
            Text(
              'BẾP TRUNG TÂM F&B',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                letterSpacing: 1.2,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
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
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF1F5F9), // Slate 100
              Color(0xFFF8FAFC), // Slate 50
            ],
          ),
        ),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWelcomeSection(context),
                  const SizedBox(height: 16),
                  _buildDashboardMetricsSection(),
                  const SizedBox(height: 28),
                  const Text(
                    'PHÂN HỆ HỆ THỐNG',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      color: Colors.black45,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildModulesList(context),
                  const SizedBox(height: 28),
                  _buildSystemStatusSection(),
                ],
              ),
            ),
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
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Chào buổi sáng ☀️';
    } else if (hour < 18) {
      greeting = 'Chào buổi chiều ☕';
    } else {
      greeting = 'Chào buổi tối 🌙';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00ACC1).withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF00ACC1).withOpacity(0.15), width: 2),
            ),
            child: CircleAvatar(
              radius: 26,
              backgroundColor: const Color(0xFF00ACC1).withOpacity(0.08),
              child: const Icon(
                Icons.person_rounded,
                color: Color(0xFF00ACC1),
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: const TextStyle(
                    color: Color(0xFF00ACC1),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.user.name.isNotEmpty ? widget.user.name : 'Nhân viên hệ thống',
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.user.email,
                  style: const TextStyle(color: Colors.black45, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModulesList(BuildContext context) {
    final bool isManager = widget.user.role == UserRole.manager;
    final bool isKitchen = widget.user.role == UserRole.kitchenStaff;
    final bool isStore = widget.user.role == UserRole.storeStaff;

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildModuleListItem(
          context: context,
          title: 'QUẢN LÝ VẬN HÀNH',
          subtitle: 'Quản lý thực đơn, kho hàng, nhà cung cấp và thống kê báo cáo toàn hệ thống.',
          icon: Icons.admin_panel_settings_rounded,
          color: const Color(0xFF34C759),
          isEnabled: isManager,
          targetPage: const ManagerDashboardPage(),
        ),
        const SizedBox(height: 12),
        _buildModuleListItem(
          context: context,
          title: 'BẾP TRUNG TÂM',
          subtitle: 'Tiếp nhận yêu cầu nguyên liệu từ cửa hàng, chế biến, đóng gói và điều phối vận chuyển.',
          icon: Icons.soup_kitchen_rounded,
          color: const Color(0xFF007AFF),
          isEnabled: isManager || isKitchen,
          targetPage: const KitchenDashboardPage(),
        ),
        const SizedBox(height: 12),
        _buildModuleListItem(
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
  }

  Widget _buildModuleListItem({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isEnabled,
    required Widget targetPage,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isEnabled ? Colors.white : const Color(0xFFF1F5F9).withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isEnabled 
              ? Colors.black.withOpacity(0.04) 
              : Colors.black.withOpacity(0.02),
          width: 1.5,
        ),
        boxShadow: isEnabled
            ? [
                BoxShadow(
                  color: color.withOpacity(0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                )
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: isEnabled
              ? () {
                  Navigator.push(
                    context,
                    _createSlideRoute(targetPage),
                  );
                }
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Gradient Icon Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isEnabled
                          ? [color, color.withOpacity(0.8)]
                          : [Colors.grey.shade300, Colors.grey.shade400],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: isEnabled
                        ? [
                            BoxShadow(
                              color: color.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            )
                          ]
                        : null,
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: isEnabled ? const Color(0xFF0F172A) : Colors.black38,
                              letterSpacing: 0.5,
                            ),
                          ),
                          if (!isEnabled) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.04),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.lock_rounded, size: 10, color: Colors.black26),
                                  SizedBox(width: 2),
                                  Text(
                                    'BỊ KHÓA',
                                    style: TextStyle(fontSize: 8, color: Colors.black26, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            )
                          ]
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: isEnabled ? Colors.black54 : Colors.black26,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                if (isEnabled)
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: color.withOpacity(0.7),
                    size: 14,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSystemStatusSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black.withOpacity(0.03)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFF34C759),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Cửa hàng & Bếp trung tâm trực tuyến',
            style: TextStyle(
              color: Colors.black45,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          const Text(
            'Phiên bản 1.0.0',
            style: TextStyle(
              color: Colors.black38,
              fontSize: 11,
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

  Route _createSlideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        final offsetAnimation = animation.drive(tween);

        return SlideTransition(
          position: offsetAnimation,
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildDashboardMetricsSection() {
    final user = widget.user;
    final now = DateTime.now();
    final formattedDate = "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";
    
    String roleText = 'Nhân viên';
    Color roleColor = Colors.grey;
    IconData roleIcon = Icons.person_outline_rounded;
    switch (user.role) {
      case UserRole.manager:
        roleText = 'Quản lý';
        roleColor = const Color(0xFF34C759);
        roleIcon = Icons.admin_panel_settings_rounded;
        break;
      case UserRole.kitchenStaff:
        roleText = 'Bếp Trung Tâm';
        roleColor = const Color(0xFF007AFF);
        roleIcon = Icons.soup_kitchen_rounded;
        break;
      case UserRole.storeStaff:
        roleText = 'Cửa Hàng';
        roleColor = const Color(0xFFFFB300);
        roleIcon = Icons.storefront_rounded;
        break;
    }

    return Row(
      children: [
        _buildMetricItem(
          label: 'PHÂN QUYỀN',
          value: roleText,
          icon: roleIcon,
          color: roleColor,
        ),
        const SizedBox(width: 12),
        _buildMetricItem(
          label: 'NGÀY LÀM VIỆC',
          value: formattedDate,
          icon: Icons.calendar_today_rounded,
          color: Colors.blueGrey,
        ),
        const SizedBox(width: 12),
        _buildMetricItem(
          label: 'HỆ THỐNG',
          value: 'Trực tuyến',
          icon: Icons.lens_rounded,
          color: const Color(0xFF34C759),
          isPulse: true,
        ),
      ],
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    bool isPulse = false,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withOpacity(0.04)),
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
            Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: Colors.black38,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (isPulse)
                  _PulseDot(color: color)
                else
                  Icon(icon, size: 14, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  final Color color;
  const _PulseDot({required this.color});

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
