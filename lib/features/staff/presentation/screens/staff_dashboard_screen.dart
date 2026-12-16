// lib/features/staff/presentation/screens/staff_dashboard_screen.dart
import 'package:flutter/material.dart';

import '../../../../app/widgets/change_device_role_button.dart';

class StaffDashboardScreen extends StatelessWidget {
  const StaffDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Paleta de colores extraída de la imagen
    const backgroundColor = Color(0xFFFAF8F5);
    const textDarkColor = Color(0xFF2D2A26);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Consola de Despacho y Mesas',
          style: TextStyle(
            color: textDarkColor,
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
        iconTheme: const IconThemeData(color: textDarkColor),
        actions: [
          const ChangeDeviceRoleButton(),
          IconButton(
            icon: const Badge(
              label: Text('1'),
              backgroundColor: Color(0xFF8C6249), // Marrón característico
              child: Icon(
                Icons.notifications_none_outlined,
                color: textDarkColor,
              ),
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 960;
          final tables = Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isCompact ? 2 : 3,
                  crossAxisSpacing: 24,
                  mainAxisSpacing: 24,
                  childAspectRatio: 1.1,
                ),
                itemCount: 9,
                itemBuilder: (context, index) =>
                    TableGridTile(tableNumber: index + 1),
              ),
            ),
          );
          const orders = Expanded(flex: 2, child: ReadyOrdersSidebar());

          return isCompact
              ? Column(
                  children: [
                    tables,
                    const Divider(height: 1, color: Color(0xFFEAE5DE)),
                    orders,
                  ],
                )
              : Row(
                  children: [
                    tables,
                    const VerticalDivider(width: 1, color: Color(0xFFEAE5DE)),
                    orders,
                  ],
                );
        },
      ),
    );
  }
}

class TableGridTile extends StatelessWidget {
  final int tableNumber;
  const TableGridTile({super.key, required this.tableNumber});

  @override
  Widget build(BuildContext context) {
    final bool isOccupied = tableNumber % 3 == 0;
    final bool hasReadyItems = tableNumber == 3;

    // Colores basados en los estados de la imagen
    Color cardBgColor = Colors.white;
    Color statusBgColor = const Color(0xFFF7F5F0);
    Color statusTextColor = const Color(0xFF7A756E);
    String statusText = 'Libre';

    if (hasReadyItems) {
      statusBgColor = const Color(0xFFEBF7EE);
      statusTextColor = const Color(0xFF4B845C);
      statusText = 'LISTO PARA ENTREGA';
    } else if (isOccupied) {
      statusBgColor = const Color(0xFFFFF2E6);
      statusTextColor = const Color(0xFFD47A2A);
      statusText = 'EN PREPARACIÓN';
    }

    return Container(
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasReadyItems
              ? const Color(0xFF4B845C).withValues(alpha: 0.3)
              : const Color(0xFFEAE5DE),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mesa $tableNumber',
                      style: const TextStyle(
                        color: Color(0xFF2D2A26),
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    Icon(
                      hasReadyItems
                          ? Icons.receipt_long_outlined
                          : Icons.restaurant_menu,
                      color: const Color(0xFF9C968E),
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Estado',
                      style: TextStyle(
                        color: Color(0xFF9C968E),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusBgColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusTextColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ReadyOrdersSidebar extends StatelessWidget {
  const ReadyOrdersSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Alertas de Entrega / Cobro',
            style: TextStyle(
              color: Color(0xFF2D2A26),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: 2,
              itemBuilder: (context, index) => Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEAE5DE), width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Orden #10${24 + index}',
                                style: const TextStyle(
                                  color: Color(0xFF2D2A26),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Mesa ${index + 3}',
                                style: const TextStyle(
                                  color: Color(0xFF7A756E),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBF7EE),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'LISTO PARA ENTREGA',
                              style: TextStyle(
                                color: Color(0xFF4B845C),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(color: Color(0xFFF2EFEA), height: 1),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                side: const BorderSide(
                                  color: Color(0xFFEAE5DE),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {},
                              child: const Text(
                                'Cobrar (€12.50)',
                                style: TextStyle(
                                  color: Color(0xFF2D2A26),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                backgroundColor: const Color(
                                  0xFF8C6249,
                                ), // Marrón del botón "Marcar entregado"
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {},
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check, size: 16),
                                  SizedBox(width: 6),
                                  Text(
                                    'Entregado',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
