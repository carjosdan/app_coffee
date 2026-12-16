import 'package:app_coffee/app/constants/app_styles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import 'features/analytics/presentation/screens/inventory_analytics_screen.dart';
import 'features/consumer/presentation/screens/kiosk_menu_screen_tablet.dart';
import 'features/consumer/presentation/screens/kiosk_menu_screen_mobile.dart';
import 'features/staff/presentation/screens/staff_dashboard_screen.dart';
import 'features/core/presentation/providers/device_role_provider.dart';
import 'features/kitchen/presentation/screens/kds_monitor_screen.dart';
import 'app/config/router.dart';

void main() {
  runApp(const ProviderScope(child: AppCoffee()));
}

class AppCoffee extends ConsumerWidget {
  const AppCoffee({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(deviceRoleProvider);
    final Widget home = switch (role) {
      DeviceRole.setup => const SetupHardwareScreen(),
      DeviceRole.consumer => LayoutBuilder(
        builder: (context, constraints) {
          return constraints.maxWidth < 600
              ? const KioskMenuScreenMobile()
              : const KioskMenuScreenTablet();
        },
      ),
      DeviceRole.staff => const StaffDashboardScreen(),
      DeviceRole.kitchen => const KdsMonitorScreen(),
      DeviceRole.analytics => const InventoryAnalyticsScreen(),
    };

    return MaterialApp(
      title: 'App Coffee',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: .fromSeed(seedColor: AppStyles.lightOcher)),
      home: home,
    );
  }
}
