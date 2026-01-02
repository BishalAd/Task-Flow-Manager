import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/profile_provider.dart';
import 'login_page.dart';
import '../home/presentation/pages/admin_home_page.dart';
import '../home/presentation/pages/employee_home_page.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});
  
  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  bool _initialized = false;
  
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }
  
  Future<void> _initializeApp() async {
    // Wait a bit for any initial setup
    await Future.delayed(const Duration(milliseconds: 500));
    
    final authState = ref.read(authProvider);
    final profileState = ref.read(profileProvider);
    
    authState.when(
      data: (user) {
        if (user != null) {
          // User is logged in, check profile
          profileState.when(
            data: (profile) {
              if (profile != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (profile.role == 'admin') {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const AdminHomePage()),
                    );
                  } else {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const EmployeeHomePage()),
                    );
                  }
                });
              } else {
                // Profile not loaded yet, show login
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                });
              }
            },
            loading: () {
              // Still loading profile, wait
              Future.delayed(const Duration(seconds: 2), () {
                if (!mounted) return;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                });
              });
            },
            error: (error, stack) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              });
            },
          );
        } else {
          // No user logged in
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const LoginPage()),
            );
          });
        }
      },
      loading: () {
        // Still loading auth state
        Future.delayed(const Duration(seconds: 2), () {
          if (!mounted) return;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const LoginPage()),
            );
          });
        });
      },
      error: (error, stack) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const LoginPage()),
          );
        });
      },
    );
    
    setState(() {
      _initialized = true;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.task_alt,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 24),
            const Text(
              'Task Flow Manager',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (!_initialized)
              const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}