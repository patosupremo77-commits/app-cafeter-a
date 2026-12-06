import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/accessibility_provider.dart';
import '../../providers/admin_provider.dart';
import 'admin_menu_screen.dart';
import 'admin_settings_screen.dart';
import '../vendor/vendor_orders_screen.dart';
import '../auth/login_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final access = context.watch<AccessibilityProvider>();
    final admin = context.watch<AdminProvider>();

    return Scaffold(
      backgroundColor: access.backgroundColor,
      appBar: AppBar(
        backgroundColor: access.primaryColor,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Text(
          'Administrar menú',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20 * access.textScaleFactor,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Estado de la cafetería
            _buildStatusCard(context, admin, access),
            const SizedBox(height: 24),

            // Opciones del módulo admin
            Text(
              'Gestión',
              style: TextStyle(
                fontSize: 16 * access.textScaleFactor,
                fontWeight: FontWeight.w700,
                color: access.textColor,
              ),
            ),
            const SizedBox(height: 14),
            _buildAdminOptions(context, access),
            const SizedBox(height: 24),

            // Resumen rápido
            Text(
              'Resumen',
              style: TextStyle(
                fontSize: 16 * access.textScaleFactor,
                fontWeight: FontWeight.w700,
                color: access.textColor,
              ),
            ),
            const SizedBox(height: 14),
            _buildSummary(admin, access),
          ],
        ),
      ),
    );
  }

  // ── Estado cafetería ──────────────────────────────────────────────────────

  Widget _buildStatusCard(
      BuildContext context, AdminProvider admin, AccessibilityProvider access) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: admin.isOpen
            ? (access.highContrast ? const Color(0xFF004D00) : const Color(0xFFE8F5E9))
            : (access.highContrast ? const Color(0xFF2A0000) : const Color(0xFFFFF3E0)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: admin.isOpen ? access.primaryColor : const Color(0xFFE65100),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Icon(
            admin.isOpen ? Icons.store_outlined : Icons.store_mall_directory_outlined,
            size: 36,
            color: admin.isOpen ? access.primaryColor : const Color(0xFFE65100),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  admin.isOpen ? 'Cafetería abierta' : 'Cafetería cerrada',
                  style: TextStyle(
                    fontSize: 16 * access.textScaleFactor,
                    fontWeight: FontWeight.w700,
                    color: access.textColor,
                  ),
                ),
                Text(
                  '${admin.openTimeLabel} – ${admin.closeTimeLabel}',
                  style: TextStyle(
                    fontSize: 13 * access.textScaleFactor,
                    color: access.secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: admin.isOpen,
            activeThumbColor: access.primaryColor,
            onChanged: (_) => admin.toggleCafeteria(),
          ),
        ],
      ),
    );
  }

  // ── Opciones del admin ────────────────────────────────────────────────────

  Widget _buildAdminOptions(BuildContext context, AccessibilityProvider access) {
    final options = [
      _AdminOption(
        icon: Icons.receipt_long_outlined,
        label: 'Recepción de pedidos',
        subtitle: 'Ver y gestionar pedidos activos',
        color: const Color(0xFFE65100),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const VendorOrdersScreen()),
        ),
      ),
      _AdminOption(
        icon: Icons.restaurant_menu_outlined,
        label: 'Gestión del menú',
        subtitle: 'Agregar, editar y eliminar productos',
        color: access.primaryColor,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AdminMenuScreen()),
        ),
      ),
      _AdminOption(
        icon: Icons.settings_outlined,
        label: 'Control de existencias\ny horario',
        subtitle: 'Configurar horario de atención',
        color: const Color(0xFF1565C0),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AdminSettingsScreen()),
        ),
      ),
    ];

    return Column(
      children: options.map((o) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _AdminOptionCard(option: o, access: access),
      )).toList(),
    );
  }

  // ── Resumen rápido ────────────────────────────────────────────────────────

  Widget _buildSummary(AdminProvider admin, AccessibilityProvider access) {
    final total = admin.products.length;
    final available = admin.products.where((p) => p.isAvailable).length;
    final unavailable = total - available;

    return Row(
      children: [
        Expanded(child: _SummaryCard(value: '$total', label: 'Productos totales', color: access.primaryColor, access: access)),
        const SizedBox(width: 12),
        Expanded(child: _SummaryCard(value: '$available', label: 'Disponibles', color: const Color(0xFF2E7D32), access: access)),
        const SizedBox(width: 12),
        Expanded(child: _SummaryCard(value: '$unavailable', label: 'No disponibles', color: Colors.red.shade600, access: access)),
      ],
    );
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _AdminOption {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _AdminOption({required this.icon, required this.label, required this.subtitle, required this.color, required this.onTap});
}

class _AdminOptionCard extends StatelessWidget {
  final _AdminOption option;
  final AccessibilityProvider access;
  const _AdminOptionCard({required this.option, required this.access});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: option.onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: access.cardColor,
            borderRadius: BorderRadius.circular(14),
            border: access.highContrast ? Border.all(color: Colors.white24) : null,
            boxShadow: [
              if (!access.highContrast)
                BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 8, offset: const Offset(0, 3)),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(color: option.color.withAlpha(25), shape: BoxShape.circle),
                child: Icon(option.icon, color: option.color, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(option.label, style: TextStyle(fontSize: 15 * access.textScaleFactor, fontWeight: FontWeight.w700, color: access.textColor)),
                    Text(option.subtitle, style: TextStyle(fontSize: 12 * access.textScaleFactor, color: access.secondaryTextColor)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: access.secondaryTextColor),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final AccessibilityProvider access;
  const _SummaryCard({required this.value, required this.label, required this.color, required this.access});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: access.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: access.highContrast ? Border.all(color: Colors.white24) : null,
        boxShadow: [if (!access.highContrast) BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 26 * access.textScaleFactor, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11 * access.textScaleFactor, color: access.secondaryTextColor, height: 1.3)),
        ],
      ),
    );
  }
}
