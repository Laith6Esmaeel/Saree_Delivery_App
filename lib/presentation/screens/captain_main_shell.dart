import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/captain_user_model.dart';
import '../../logic/duty/captain_duty_bloc.dart';
import '../../logic/order/captain_order_bloc.dart';
import 'custody/custody_wallet_screen.dart';
import 'dashboard/captain_home_screen.dart';
import 'settings/captain_settings_screen.dart';

class CaptainMainShell extends StatefulWidget {
  final CaptainUserModel user;
  const CaptainMainShell({super.key, required this.user});

  @override
  State<CaptainMainShell> createState() => _CaptainMainShellState();
}

class _CaptainMainShellState extends State<CaptainMainShell> {
  int _index = 0;

  final List<Widget> _screens = const [
    CaptainHomeScreen(),
    CustodyWalletScreen(),
    CaptainSettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    final profile = widget.user.captainProfile;
    if (profile != null) {
      context.read<CaptainDutyBloc>().add(InitDutyAndCustodyEvent(profile));
      context.read<CaptainOrderBloc>().add(StartCaptainMissionListenerEvent(profile.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: Colors.white,
        indicatorColor: AppTheme.softPink,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.delivery_dining_outlined),
            selectedIcon: Icon(Icons.delivery_dining_rounded, color: AppTheme.primaryRed),
            label: 'المهام والرادار',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded, color: AppTheme.primaryRed),
            label: 'صندوق العهدة',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded, color: AppTheme.primaryRed),
            label: 'الإعدادات',
          ),
        ],
      ),
    );
  }
}