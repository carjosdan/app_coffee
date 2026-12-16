import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/core/presentation/providers/device_role_provider.dart';

class ChangeDeviceRoleButton extends ConsumerWidget {
  const ChangeDeviceRoleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: 'Cambiar perfil del dispositivo',
      onPressed: () =>
          ref.read(deviceRoleProvider.notifier).state = DeviceRole.setup,
      icon: const Icon(Icons.swap_horiz),
    );
  }
}
