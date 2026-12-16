// lib/features/core/presentation/providers/device_role_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DeviceRole { setup, consumer, staff, kitchen, analytics }

final deviceRoleProvider = StateProvider<DeviceRole>((ref) => DeviceRole.setup);
