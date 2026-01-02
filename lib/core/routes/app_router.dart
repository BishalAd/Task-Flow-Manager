import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/home/presentation/pages/admin_home_page.dart';
import '../../features/home/presentation/pages/employee_home_page.dart';
import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case '/admin':
        return MaterialPageRoute(builder: (_) => const AdminHomePage());
      case '/employee':
        return MaterialPageRoute(builder: (_) => const EmployeeHomePage());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
  
  static String? getInitialRoute(WidgetRef ref) {
    final authState = ref.read(authProvider);
    final profileState = ref.read(profileProvider);
    
    return authState.when(
      data: (user) {
        if (user == null) return '/login';
        
        return profileState.when(
          data: (profile) {
            if (profile == null) return '/login';
            return profile.isAdmin ? '/admin' : '/employee';
          },
          loading: () => null,
          error: (_, __) => '/login',
        );
      },
      loading: () => null,
      error: (_, __) => '/login',
    );
  }
}