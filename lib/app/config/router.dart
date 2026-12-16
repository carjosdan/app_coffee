import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import '../../features/core/presentation/providers/device_role_provider.dart';

class SetupHardwareScreen extends ConsumerStatefulWidget {
  const SetupHardwareScreen({super.key});

  @override
  ConsumerState<SetupHardwareScreen> createState() =>
      _SetupHardwareScreenState();
}

class _SetupHardwareScreenState extends ConsumerState<SetupHardwareScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Selecciona el perfil de este dispositivo',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                for (final (role, label, icon) in [
                  (DeviceRole.consumer, 'Kiosco de pedidos', Icons.local_cafe),
                  (DeviceRole.staff, 'Consola de personal', Icons.room_service),
                  (DeviceRole.kitchen, 'Monitor de cocina', Icons.restaurant),
                  (
                    DeviceRole.analytics,
                    'Analítica de inventario',
                    Icons.analytics,
                  ),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                      ),
                      onPressed: () =>
                          ref.read(deviceRoleProvider.notifier).state = role,
                      icon: Icon(icon),
                      label: Text(label),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
