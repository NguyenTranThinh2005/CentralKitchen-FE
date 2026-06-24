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

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependency injection for 'prod' environment (Backend API)
  configureDependencies(environment: Environment.prod);
  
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
            seedColor: const Color(0xFF80DEEA),
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xFF121212),
          cardTheme: const CardThemeData(
            color: Color(0xFF1E1E1E),
            elevation: 2,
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
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthInitial || state is AuthLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF80DEEA)),
              ),
            ),
          );
        } else if (state is Authenticated) {
          return HomePage(user: state.user, justLoggedIn: state.justLoggedIn);
        } else {
          return const LoginPage();
        }
      },
    );
  }
}
