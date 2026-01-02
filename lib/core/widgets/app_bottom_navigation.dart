import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/providers/profile_provider.dart';

class AppBottomNavigation extends ConsumerStatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  ConsumerState<AppBottomNavigation> createState() =>
      _AppBottomNavigationState();
}

class _AppBottomNavigationState extends ConsumerState<AppBottomNavigation> {
  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    final isAdmin = profile?.isAdmin == true;

    return BottomNavigationBar(
      currentIndex: widget.currentIndex,
      onTap: widget.onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Theme.of(context).colorScheme.primary,
      unselectedItemColor: Colors.grey,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      items: isAdmin ? _adminNavigationItems() : _employeeNavigationItems(),
    );
  }

  List<BottomNavigationBarItem> _adminNavigationItems() {
    return const [
      BottomNavigationBarItem(
        icon: Icon(Icons.dashboard),
        label: 'Dashboard',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.task),
        label: 'Tasks',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.people),
        label: 'Employees',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.assignment),
        label: 'Reports',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person),
        label: 'Profile',
      ),
    ];
  }

  List<BottomNavigationBarItem> _employeeNavigationItems() {
    return const [
      BottomNavigationBarItem(
        icon: Icon(Icons.dashboard),
        label: 'Dashboard',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.task),
        label: 'Tasks',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.calendar_view_day),
        label: 'Attendance',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.assignment),
        label: 'Reports',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person),
        label: 'Profile',
      ),
    ];
  }
}