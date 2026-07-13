import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:central_kitchen_fe/core/di/injection.dart';
import 'package:central_kitchen_fe/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:central_kitchen_fe/features/auth/presentation/cubit/auth_state.dart';
import 'package:central_kitchen_fe/features/auth/presentation/pages/login_page.dart';
import 'package:central_kitchen_fe/features/auth/presentation/pages/home_page.dart';
import 'package:central_kitchen_fe/features/kitchen/presentation/cubit/kitchen_order_cubit.dart';
import 'package:central_kitchen_fe/features/manager/presentation/cubit/manager_cubit.dart';
import 'package:central_kitchen_fe/features/store/presentation/cubit/store_order_cubit.dart';

import 'package:central_kitchen_fe/core/network/api_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependency injection for 'prod' environment (Real API / Database)
  configureDependencies(environment: Environment.prod);
  
  // Load saved token from SharedPreferences
  await getIt<TokenManager>().init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<AuthCubit>()..checkAuth()),
        BlocProvider(create: (context) => getIt<StoreOrderCubit>()),
        BlocProvider(create: (context) => getIt<KitchenOrderCubit>()),
        BlocProvider(create: (context) => getIt<ManagerCubit>()),
      ],
      child: MaterialApp(
        title: 'Bếp Trung Tâm F&B',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF00ACC1),
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFF8FAFC),
          cardTheme: const CardThemeData(
            color: Colors.white,
            elevation: 2,
            shadowColor: Colors.black12,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Color(0xFF0F172A),
            elevation: 0,
          ),
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          Widget child;
          if (state is AuthInitial || state is AuthLoading) {
            child = const Scaffold(
              key: ValueKey('loading'),
              body: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF80DEEA)),
                ),
              ),
            );
          } else if (state is Authenticated) {
            child = HomePage(
              key: const ValueKey('home'),
              user: state.user,
              justLoggedIn: state.justLoggedIn,
            );
          } else {
            child = const LoginPage(key: ValueKey('login'));
          }

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            switchInCurve: Curves.easeInOutCubic,
            switchOutCurve: Curves.easeInOutCubic,
            transitionBuilder: (Widget child, Animation<double> animation) {
              final positionAnimation = Tween<Offset>(
                begin: const Offset(0.0, 0.05),
                end: Offset.zero,
              ).animate(animation);

              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: positionAnimation,
                  child: child,
                ),
              );
            },
            child: child,
          );
        },
      ),
    );
  }
}
