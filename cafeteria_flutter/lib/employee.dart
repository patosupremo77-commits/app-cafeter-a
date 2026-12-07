import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'common.dart';

class EmployeeHome extends StatefulWidget {
  const EmployeeHome({super.key});
  @override
  State<EmployeeHome> createState() => _EmployeeHomeState();
}

class _EmployeeHomeState extends State<EmployeeHome> {
  int i = 0;

  final GlobalKey _keyActivos = GlobalKey();
  final GlobalKey _keyMenuLectura = GlobalKey();
  final GlobalKey _keyHistorial = GlobalKey();
  final GlobalKey _keyAyuda = GlobalKey();

  BuildContext? _showCaseContext;

  @override
  void initState() {
    super.initState();
    _iniciarTourEmpleado();
  }

  Future<void> _iniciarTourEmpleado() async {
    final prefs = await SharedPreferences.getInstance();
    final visto = prefs.getBool('employee_tour_visto') ?? false;
    if (!visto && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_showCaseContext != null) {
          ShowCaseWidget.of(_showCaseContext!).startShowCase([
            _keyActivos,
            _keyMenuLectura,
            _keyHistorial,
            _keyAyuda,
          ]);
        }
      });
      await prefs.setBool('employee_tour_visto', true);
    }
  }

  void _repetirTour() {
    if (_showCaseContext != null) {
      ShowCaseWidget.of(_showCaseContext!).startShowCase([
        _keyActivos,
        _keyMenuLectura,
        _keyHistorial,
        _keyAyuda,
      ]);
    }
  }

  @override
  Widget build(BuildContext context) => ShowCaseWidget(
        builder: (scContext) {
          _showCaseContext = scContext;
          return Scaffold(
            appBar: AppBar(
              title: const Text('🧑‍🍳 Panel de Empleados'),
              actions: [
                Showcase(
                  key: _keyAyuda,
                  title: 'Guía rápida',
                  description:
                      'Toca aquí si necesitas volver a ver cómo gestionar los pedidos.',
                  child: IconButton(
                    icon: const Icon(Icons.help_outline),
                    tooltip: 'Ver guía',
                    onPressed: _repetirTour,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  tooltip: 'Cerrar sesión',
                  onPressed: () => FirebaseAuth.instance.signOut(),
                ),
              ],
            ),
            body: Column(
              children: [
                const HorarioBanner(),
                Expanded(
                  child: [
                    const EmployeeOrdersPage(),
                    const EmployeeMenuReadOnlyPage(),
                    const EmployeeHistoryPage(),
                  ][i],
                ),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: i,
              onDestinationSelected: (v) => setState(() => i = v),
              destinations: [
                NavigationDestination(
                  icon: Showcase(
                    key: _keyActivos,
                    title: 'Pedidos en curso',
                    description:
                        'Recibe órdenes nuevas, márcalas en preparación y confirma su entrega.',
                    child: const Icon(Icons.receipt_long),
                  ),
                  label: 'Pedidos',
                ),
                NavigationDestination(
                  icon: Showcase(
                    key: _keyMenuLectura,
                    title: 'Consulta de menú',
                    description:
                        'Revisa precios y productos activos en catálogo (solo lectura).',
                    child: const Icon(Icons.menu_book),
                  ),
                  label: 'Menú',
                ),
                NavigationDestination(
                  icon: Showcase(
                    key: _keyHistorial,
                    title: 'Historial del día',
                    description:
                        'Consulta los pedidos que ya fueron entregados o cancelados.',
                    child: const Icon(Icons.history),
                  ),
                  label: 'Entregados',
                ),
              ],
            ),
          );
        },
      );
}

class EmployeeOrdersPage extends StatefulWidget {
  const EmployeeOrdersPage({super.key});
  @override
  State<EmployeeOrdersPage> createState() => _EmployeeOrdersPageState();
}

class _EmployeeOrdersPageState extends State<EmployeeOrdersPage> {
  String filtro = 'todos';

  Color _colorEstado(String st) {
    switch (st) {
      case 'recibido':
        return Colors.orange;
      case 'preparando':
        return Colors.blue;
      case 'listo':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                for (final item in [
                  ('todos', 'Todos'),
                  ('recibido', 'Nuevos'),
                  ('preparando', 'Preparando'),
                  ('listo', 'Listos para entregar'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(item.$2),
                      selected: filtro == item.$1,
                      onSelected: (_) => setState(() => filtro = item.$1),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: db
                  .collection('orders')
                  .orderBy('createdAt', descending: false)
                  .limit(80)
                  .snapshots(),
              builder: (c, s) {
                if (!s.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final activos = s.data!.docs.where((d) {
                  final st = d['status'] as String;
                  if (!['recibido', 'preparando', 'listo'].contains(st)) {
                    return false;
                  }
                  if (filtro != 'todos' && st != filtro) return false;
                  return true;
                }).toList();

                if (activos.isEmpty) {
                  return const Center(
                    child: Text('No hay pedidos pendientes en esta sección.'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: activos.length,
                  itemBuilder: (_, idx) {
                    final d = activos[idx];
                    final o = d.data() as Map<String, dynamic>;
                    final st = o['status'] as String;
                    final nx = flujo[flujo.indexOf(st) + 1];
                    final etiqueta = {
                      'preparando': 'Aceptar y preparar',
                      'listo': 'Marcar como listo',
                      'entregado': 'Confirmar entrega',
                    }[nx]!;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '#${d.id.substring(d.id.length - 4).toUpperCase()} · ${o['name'] ?? 'Cliente'}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    estados[st] ?? st,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                  backgroundColor: _colorEstado(st),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                            const Divider(),
                            Text(
                              (o['items'] as List)
                                  .map((x) =>
                                      '• ${x['qty']}× ${x['name']}${x['type'] == 'tienda' ? ' 🛍️' : ''}')
                                  .join('\n'),
                              style: const TextStyle(fontSize: 15),
                            ),
                            if ((o['notes'] ?? '').toString().trim().isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  'Nota: ${o['notes']}',
                                  style: TextStyle(
                                    color: Colors.amber.shade900,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 8),
                            Text(
                              'Total: ${money(o['total'] ?? 0)}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (st == 'recibido')
                                  TextButton.icon(
                                    icon: const Icon(Icons.close, size: 18),
                                    label: const Text('Rechazar pedido'),
                                    onPressed: () async {
                                      final ok = await showDialog<bool>(
                                        context: context,
                                        builder: (x) => AlertDialog(
                                          title: const Text('¿Rechazar pedido?'),
                                          content: const Text(
                                            'Se notificará al cliente que el pedido fue cancelado.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(x, false),
                                              child: const Text('Volver'),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(x, true),
                                              child: const Text('Rechazar'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (ok == true) {
                                        await d.reference.update({
                                          'status': 'cancelado',
                                          'motivo': 'Rechazado en barra',
                                        });
                                      }
                                    },
                                  )
                                else
                                  const SizedBox.shrink(),
                                FilledButton.icon(
                                  icon: Icon(
                                    nx == 'preparando'
                                        ? Icons.soup_kitchen
                                        : nx == 'listo'
                                            ? Icons.notifications_active
                                            : Icons.check_circle,
                                  ),
                                  label: Text(etiqueta),
                                  onPressed: () async {
                                    await d.reference.update({
                                      'status': nx,
                                      'updatedBy':
                                          FirebaseAuth.instance.currentUser?.email,
                                    });
                                    if (context.mounted) {
                                      snack(context, 'Pedido actualizado a ${estados[nx]}.');
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      );
}

class EmployeeMenuReadOnlyPage extends StatelessWidget {
  const EmployeeMenuReadOnlyPage({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot>(
        stream: db.collection('menu').snapshots(),
        builder: (c, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          if (s.data!.docs.isEmpty) {
            return const Center(child: Text('No hay productos registrados.'));
          }
          return ListView(
            padding: const EdgeInsets.all(10),
            children: s.data!.docs.map((d) {
              final p = d.data() as Map<String, dynamic>;
              final disponible = p['available'] != false;
              return Card(
                child: ListTile(
                  leading: foto(p['photoUrl']),
                  title: Text('${p['name']} · ${money(p['price'] ?? 0)}'),
                  subtitle: Text(
                    p['type'] == 'tienda'
                        ? 'Tienda · existencias: ${p['stock'] ?? 0}'
                        : 'Comida',
                  ),
                  trailing: Chip(
                    label: Text(
                      disponible ? 'Activo' : 'Oculto',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      );
}

class EmployeeHistoryPage extends StatelessWidget {
  const EmployeeHistoryPage({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot>(
        stream: db
            .collection('orders')
            .orderBy('createdAt', descending: true)
            .limit(40)
            .snapshots(),
        builder: (c, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final cerrados = s.data!.docs
              .where((d) => ['entregado', 'cancelado'].contains(d['status']))
              .toList();
          if (cerrados.isEmpty) {
            return const Center(child: Text('Aún no hay pedidos entregados hoy.'));
          }
          return ListView(
            padding: const EdgeInsets.all(10),
            children: cerrados.map((d) {
              final o = d.data() as Map<String, dynamic>;
              final esEntregado = o['status'] == 'entregado';
              return Card(
                child: ListTile(
                  leading: Icon(
                    esEntregado ? Icons.check_circle : Icons.cancel,
                    color: esEntregado ? Colors.green : Colors.red,
                  ),
                  title: Text(
                    '#${d.id.substring(d.id.length - 4).toUpperCase()} · ${o['name'] ?? 'Cliente'}',
                  ),
                  subtitle: Text(
                    (o['items'] as List)
                        .map((x) => '${x['qty']}× ${x['name']}')
                        .join(', '),
                  ),
                  trailing: Text(
                    money(o['total'] ?? 0),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              );
            }).toList(),
          );
        },
      );
}