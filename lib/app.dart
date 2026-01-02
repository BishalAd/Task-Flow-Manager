import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'core/routes/app_router.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/home/presentation/pages/admin_home_page.dart';
import 'features/home/presentation/pages/employee_home_page.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/profile_provider.dart';

class App extends ConsumerWidget {
  const App({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final profileState = ref.watch(profileProvider);
    
    return authState.when(
      data: (user) {
        if (user == null) {
          return const LoginPage();
        }
        
        return profileState.when(
          data: (profile) {
            if (profile == null) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            
            return profile.isAdmin ? const AdminHomePage() : const EmployeeHomePage();
          },
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => const LoginPage(),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => const LoginPage(),
    );
  }
}