import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'common.dart';

class StaffHome extends StatefulWidget {
  const StaffHome({super.key});
  @override
  State<StaffHome> createState() => _StaffHomeState();
}

class _StaffHomeState extends State<StaffHome> {
  int i = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('☕ Panel de Administrador'),
          actions: [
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
            const StockAlertBanner(),
            Expanded(
              child: [
                const KitchenPage(),
                const AdminOrdersAndTicketsPage(),
                const AdminSystemReportPage(),
                const MenuAdminPage(),
                const HoursPage(),
              ][i],
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: i,
          onDestinationSelected: (v) => setState(() => i = v),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.soup_kitchen),
              label: 'Pedidos',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long),
              label: 'Auditoría',
            ),
            NavigationDestination(
              icon: Icon(Icons.analytics_outlined),
              label: 'Sesiones',
            ),
            NavigationDestination(
              icon: Icon(Icons.restaurant_menu),
              label: 'Menú',
            ),
            NavigationDestination(
              icon: Icon(Icons.schedule),
              label: 'Horario',
            ),
          ],
        ),
      );
}

// ============================================================================
// NOTIFICACIÓN GLOBAL DE PRODUCTOS AGOTADOS O EN PELIGRO DE INEXISTENCIA
// ============================================================================
class StockAlertBanner extends StatelessWidget {
  const StockAlertBanner({super.key});
  static const int umbralCritico = 3;

  void _mostrarDetalleAlertas(
    BuildContext context,
    List<QueryDocumentSnapshot> criticos,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.notifications_active, color: Colors.red),
                SizedBox(width: 8),
                Text(
                  'Alertas de Inventario Crítico',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
              ],
            ),
            const Divider(),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: criticos.length,
                itemBuilder: (_, idx) {
                  final d = criticos[idx];
                  final p = d.data() as Map<String, dynamic>;
                  final stock = (p['stock'] ?? 0) as num;
                  final oculto = p['available'] == false;
                  final agotado = stock <= 0 || oculto;

                  return ListTile(
                    leading: Icon(
                      agotado ? Icons.error : Icons.warning_amber_rounded,
                      color: agotado ? Colors.red : Colors.orange,
                    ),
                    title: Text(
                      (p['name'] ?? 'Producto').toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      oculto
                          ? 'Marcado como no disponible (agotado)'
                          : stock <= 0
                              ? 'Sin existencias (0 unidades)'
                              : '¡Peligro de inexistencia! Quedan solo $stock unidades',
                    ),
                    trailing: TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductForm(id: d.id, data: p),
                          ),
                        );
                      },
                      child: const Text('Surtir'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: db.collection('menu').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox.shrink();

        final criticos = snap.data!.docs.where((d) {
          final p = d.data() as Map<String, dynamic>;
          final disponible = p['available'] != false;
          if (!disponible) return true;
          if (p['type'] == 'tienda') {
            final stock = (p['stock'] ?? 0) as num;
            return stock <= umbralCritico;
          }
          return false;
        }).toList();

        if (criticos.isEmpty) return const SizedBox.shrink();

        return InkWell(
          onTap: () => _mostrarDetalleAlertas(context, criticos),
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade400),
            ),
            child: Row(
              children: [
                const Icon(Icons.notifications_active, color: Colors.red),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '⚠️ Alerta de stock: ${criticos.length} producto(s) agotados o por terminarse. Toca para revisar.',
                    style: TextStyle(
                      color: Colors.red.shade900,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.red),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// 1. PEDIDOS ACTIVOS EN COCINA
// ============================================================================
class KitchenPage extends StatelessWidget {
  const KitchenPage({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot>(
        stream: db
            .collection('orders')
            .orderBy('createdAt', descending: true)
            .limit(60)
            .snapshots(),
        builder: (c, s) {
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final act = s.data!.docs
              .where((d) =>
                  ['recibido', 'preparando', 'listo'].contains(d['status']))
              .toList();
          if (act.isEmpty) {
            return const Center(child: Text('Sin pedidos activos.'));
          }
          return ListView(
            padding: const EdgeInsets.all(10),
            children: act.map((d) {
              final o = d.data() as Map<String, dynamic>;
              final st = o['status'] as String;
              final nx = flujo[flujo.indexOf(st) + 1];
              final etiqueta = {
                'preparando': 'Aceptar y preparar',
                'listo': 'Marcar listo',
                'entregado': 'Entregado'
              }[nx]!;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '#${d.id.substring(d.id.length - 4).toUpperCase()} · ${o['name']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        (o['items'] as List)
                            .map((x) =>
                                '${x['qty']}× ${x['name']}${x['type'] == 'tienda' ? ' 🛍️' : ''}')
                            .join('\n'),
                      ),
                      Text('${money(o['total'] ?? 0)} · ${estados[st]}'),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () => d.reference.update({
                              'status': 'cancelado',
                              'motivo': 'Rechazado por administración',
                              'updatedBy':
                                  FirebaseAuth.instance.currentUser?.email,
                            }),
                            child: const Text('Rechazar'),
                          ),
                          FilledButton(
                            onPressed: () => d.reference.update({
                              'status': nx,
                              'updatedBy':
                                  FirebaseAuth.instance.currentUser?.email,
                              if (nx == 'entregado')
                                'deliveredAt': FieldValue.serverTimestamp(),
                            }),
                            child: Text(etiqueta),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      );
}

// ============================================================================
// 2. HISTORIAL DE VENTAS, CANCELADOS, NO ENTREGADOS Y TICKETS SUBIDOS
// ============================================================================
class AdminOrdersAndTicketsPage extends StatefulWidget {
  const AdminOrdersAndTicketsPage({super.key});
  @override
  State<AdminOrdersAndTicketsPage> createState() =>
      _AdminOrdersAndTicketsPageState();
}

class _AdminOrdersAndTicketsPageState extends State<AdminOrdersAndTicketsPage> {
  String filtro = 'todos';

  String _fmtFecha(dynamic ts) {
    if (ts is! Timestamp) return 'Sin fecha';
    final dt = ts.toDate().toLocal();
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  bool _esNoEntregadoRezagado(Map<String, dynamic> o) {
    final st = (o['status'] ?? '').toString();
    if (!['recibido', 'preparando', 'listo'].contains(st)) return false;
    final ts = o['createdAt'];
    if (ts is! Timestamp) return false;
    return DateTime.now().difference(ts.toDate()).inMinutes >= 45;
  }

  void _abrirTicket(
    BuildContext context,
    String id,
    Map<String, dynamic> o,
  ) {
    final folio = id.substring(id.length - 4).toUpperCase();
    final items = (o['items'] as List?) ?? [];
    final st = (o['status'] ?? '').toString();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.receipt_long, color: Colors.brown),
            const SizedBox(width: 8),
            Text('Ticket del Sistema #$folio'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'CAFETERÍA TESE\nComprobante Digital Registrado',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(),
              Text('Folio completo: $id', style: const TextStyle(fontSize: 11)),
              Text('Cliente: ${o['name'] ?? 'Cliente'}'),
              Text('Fecha emisión: ${_fmtFecha(o['createdAt'])}'),
              Text('Estado: ${(estados[st] ?? st).toUpperCase()}'),
              if (o['motivo'] != null)
                Text(
                  'Motivo: ${o['motivo']}',
                  style: const TextStyle(color: Colors.red),
                ),
              if (o['updatedBy'] != null)
                Text('Operador / Sesión: ${o['updatedBy']}'),
              const Divider(),
              ...items.map((x) {
                final qty = (x['qty'] ?? 1) as num;
                final price = (x['price'] ?? 0) as num;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text('${qty}x ${x['name']}')),
                      Text(money(qty * price)),
                    ],
                  ),
                );
              }),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TOTAL TICKET:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    money(o['total'] ?? 0),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          if (st != 'cancelado' && st != 'entregado')
            TextButton(
              onPressed: () async {
                await db.collection('orders').doc(id).update({
                  'status': 'cancelado',
                  'motivo': 'Marcado como no entregado por Admin',
                  'updatedBy': FirebaseAuth.instance.currentUser?.email,
                });
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Marcar No Entregado'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: db
          .collection('orders')
          .orderBy('createdAt', descending: true)
          .limit(150)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snap.data!.docs;
        double ventasTotales = 0;
        int entregadosCount = 0;
        int canceladosCount = 0;
        int noEntregadosCount = 0;

        for (final d in docs) {
          final o = d.data() as Map<String, dynamic>;
          final st = (o['status'] ?? '').toString();
          if (st == 'entregado') {
            entregadosCount++;
            ventasTotales += ((o['total'] ?? 0) as num).toDouble();
          } else if (st == 'cancelado') {
            canceladosCount++;
          } else if (_esNoEntregadoRezagado(o)) {
            noEntregadosCount++;
          }
        }

        final filtrados = docs.where((d) {
          final o = d.data() as Map<String, dynamic>;
          final st = (o['status'] ?? '').toString();
          switch (filtro) {
            case 'entregado':
              return st == 'entregado';
            case 'cancelado':
              return st == 'cancelado';
            case 'no_entregado':
              return _esNoEntregadoRezagado(o) || st == 'cancelado';
            default:
              return true;
          }
        }).toList();

        return Column(
          children: [
            // Resumen financiero y de incidencias
            Card(
              margin: const EdgeInsets.fromLTRB(10, 4, 10, 6),
              color: Colors.brown.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('Ventas Totales',
                            style: TextStyle(fontSize: 11)),
                        Text(
                          money(ventasTotales),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.brown,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Entregados',
                            style: TextStyle(fontSize: 11)),
                        Text(
                          '$entregadosCount',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Cancelados',
                            style: TextStyle(fontSize: 11)),
                        Text(
                          '$canceladosCount',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Sin entregar',
                            style: TextStyle(fontSize: 11)),
                        Text(
                          '$noEntregadosCount',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: Colors.deepOrange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Filtros de historial y tickets
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Row(
                children: [
                  for (final item in [
                    ('todos', 'Todos los Tickets (${docs.length})'),
                    ('entregado', 'Ventas / Entregados'),
                    ('cancelado', 'Cancelados'),
                    ('no_entregado', 'No entregados / Rezagados'),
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
              child: filtrados.isEmpty
                  ? const Center(
                      child: Text('No hay tickets en esta categoría.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(10),
                      itemCount: filtrados.length,
                      itemBuilder: (_, idx) {
                        final d = filtrados[idx];
                        final o = d.data() as Map<String, dynamic>;
                        final st = (o['status'] ?? '').toString();
                        final folio =
                            d.id.substring(d.id.length - 4).toUpperCase();
                        final rezagado = _esNoEntregadoRezagado(o);

                        IconData icono = Icons.receipt;
                        Color color = Colors.blueGrey;
                        if (st == 'entregado') {
                          icono = Icons.check_circle;
                          color = Colors.green;
                        } else if (st == 'cancelado') {
                          icono = Icons.cancel;
                          color = Colors.red;
                        } else if (rezagado) {
                          icono = Icons.warning_amber_rounded;
                          color = Colors.deepOrange;
                        }

                        return Card(
                          child: ListTile(
                            onTap: () => _abrirTicket(context, d.id, o),
                            leading: Icon(icono, color: color),
                            title: Text(
                              'Ticket #$folio · ${o['name'] ?? 'Cliente'}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              '${_fmtFecha(o['createdAt'])} · ${rezagado ? 'NO ENTREGADO (+45m)' : (estados[st] ?? st)}\n'
                              '${(o['items'] as List).map((x) => '${x['qty']}× ${x['name']}').join(', ')}'
                              '${o['motivo'] != null ? '\nMotivo: ${o['motivo']}' : ''}',
                            ),
                            isThreeLine: true,
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  money(o['total'] ?? 0),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                const Text(
                                  'Ver ticket',
                                  style: TextStyle(
                                      fontSize: 11, color: Colors.brown),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

// ============================================================================
// 3. REPORTE DE HORAS/FECHAS DEL SISTEMA, SESIONES Y TIEMPOS SIN PEDIDOS
// ============================================================================
class AdminSystemReportPage extends StatelessWidget {
  const AdminSystemReportPage({super.key});

  String _fmtFechaHora(dynamic ts) {
    if (ts is! Timestamp) return 'Sesión en curso';
    final dt = ts.toDate().toLocal();
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} · $h:$min';
  }

  String _fmtDuracion(Duration diff) {
    final h = diff.inHours;
    final m = diff.inMinutes.remainder(60);
    return h > 0 ? '${h}h ${m}m' : '${m} min';
  }

  @override
  Widget build(BuildContext context) {
    final usuarioActual = FirebaseAuth.instance.currentUser?.email ?? 'Admin';

    return StreamBuilder<QuerySnapshot>(
      stream: db
          .collection('settings')
          .doc('horario')
          .collection('bitacora')
          .orderBy('openedAt', descending: true)
          .limit(30)
          .snapshots(),
      builder: (context, bitacoraSnap) {
        return StreamBuilder<QuerySnapshot>(
          stream: db
              .collection('orders')
              .orderBy('createdAt', descending: true)
              .limit(60)
              .snapshots(),
          builder: (context, ordersSnap) {
            if (!bitacoraSnap.hasData || !ordersSnap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final sesiones = bitacoraSnap.data!.docs;
            final ordenes = ordersSnap.data!.docs;

            // Calcular tiempos muertos (periodos sin pedidos >= 20 minutos)
            final List tiemposMuertos = [];
            for (int idx = 0; idx < ordenes.length - 1; idx++) {
              final actual =
                  (ordenes[idx].data() as Map<String, dynamic>)['createdAt'];
              final anterior = (ordenes[idx + 1].data()
                  as Map<String, dynamic>)['createdAt'];
              if (actual is Timestamp && anterior is Timestamp) {
                final dtReciente = actual.toDate().toLocal();
                final dtPrevio = anterior.toDate().toLocal();
                final diff = dtReciente.difference(dtPrevio);
                // Solo contar dentro del mismo día y si pasaron al menos 20 min
                if (dtReciente.day == dtPrevio.day &&
                    dtReciente.month == dtPrevio.month &&
                    diff.inMinutes >= 20) {
                  final h1 =
                      '${dtPrevio.hour.toString().padLeft(2, '0')}:${dtPrevio.minute.toString().padLeft(2, '0')}';
                  final h2 =
                      '${dtReciente.hour.toString().padLeft(2, '0')}:${dtReciente.minute.toString().padLeft(2, '0')}';
                  final fecha =
                      '${dtPrevio.day.toString().padLeft(2, '0')}/${dtPrevio.month.toString().padLeft(2, '0')}/${dtPrevio.year}';
                  tiemposMuertos.add({
                    'fecha': fecha,
                    'rango': '$h1 a $h2 hrs',
                    'duracion': _fmtDuracion(diff),
                  });
                }
              }
            }

            return ListView(
              padding: const EdgeInsets.all(10),
              children: [
                // Sesión activa actual
                Card(
                  color: Colors.brown.shade50,
                  child: ListTile(
                    leading: const Icon(Icons.admin_panel_settings,
                        color: Colors.brown),
                    title: const Text(
                      'Sesión de Administrador Activa',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('Usuario conectado: $usuarioActual'),
                  ),
                ),
                const SizedBox(height: 10),

                // Sección A: Tiempos sin pedidos
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Text(
                    '⏳ Registro de tiempos sin pedidos (inactividad >= 20 min)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                if (tiemposMuertos.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(14),
                      child: Text(
                        'No se detectaron periodos prolongados sin pedidos en la jornada reciente.',
                      ),
                    ),
                  )
                else
                  ...tiemposMuertos.take(10).map(
                        (tm) => Card(
                          child: ListTile(
                            leading: const Icon(Icons.hourglass_empty,
                                color: Colors.orange),
                            title: Text('Sin pedidos: ${tm['rango']}'),
                            subtitle: Text('Fecha: ${tm['fecha']}'),
                            trailing: Chip(
                              label: Text(
                                tm['duracion']!,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      ),

                const SizedBox(height: 14),

                // Sección B: Horas y fechas en que estuvo funcionando el sistema y sesiones
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Text(
                    '🕒 Reporte de operación del sistema y turnos trabajados',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                if (sesiones.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(14),
                      child: Text(
                        'Aún no hay registros de apertura y cierre en la bitácora.',
                      ),
                    ),
                  )
                else
                  ...sesiones.map((doc) {
                    final s = doc.data() as Map<String, dynamic>;
                    final ini = s['openedAt'];
                    final fin = s['closedAt'];
                    final abierta = fin == null;
                    Duration duracion = Duration.zero;
                    if (ini is Timestamp) {
                      final endDt =
                          fin is Timestamp ? fin.toDate() : DateTime.now();
                      duracion = endDt.difference(ini.toDate());
                    }

                    return Card(
                      child: ListTile(
                        leading: Icon(
                          abierta ? Icons.play_circle_fill : Icons.check_circle,
                          color: abierta ? Colors.green : Colors.brown,
                        ),
                        title: Text(
                          'Inicio: ${_fmtFechaHora(ini)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Cierre: ${_fmtFechaHora(fin)}\n'
                          'Sesión operada por: ${s['openedBy'] ?? 'Desconocido'}'
                          '${s['closedBy'] != null ? ' · Cerró: ${s['closedBy']}' : ''}',
                        ),
                        isThreeLine: true,
                        trailing: Chip(
                          label: Text(
                            _fmtDuracion(duracion),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            );
          },
        );
      },
    );
  }
}

// ============================================================================
// 4. ADMINISTRACIÓN DE MENÚ Y EXISTENCIAS
// ============================================================================
class MenuAdminPage extends StatelessWidget {
  const MenuAdminPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const ProductForm())),
          icon: const Icon(Icons.add),
          label: const Text('Producto'),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: db.collection('menu').snapshots(),
          builder: (c, s) {
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (s.data!.docs.isEmpty) {
              return const Center(
                  child: Text('Menú vacío. Agrega el primer producto.'));
            }
            return ListView(
              padding: const EdgeInsets.only(bottom: 80),
              children: s.data!.docs.map((d) {
                final p = d.data() as Map<String, dynamic>;
                final stock = (p['stock'] ?? 0) as num;
                final bajoStock = p['type'] == 'tienda' && stock <= 3;
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    leading: foto(p['photoUrl']),
                    title: Text('${p['name']} · ${money(p['price'] ?? 0)}'),
                    subtitle: Text(
                      '${p['type'] == 'tienda' ? 'Tienda · existencias: $stock${bajoStock ? ' ⚠️' : ''}' : 'Comida'} · ${p['available'] == false ? 'Oculto' : 'Visible'}',
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductForm(id: d.id, data: p),
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: c,
                          builder: (x) => AlertDialog(
                            title: const Text('¿Eliminar producto?'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(x, false),
                                  child: const Text('No')),
                              TextButton(
                                  onPressed: () => Navigator.pop(x, true),
                                  child: const Text('Sí')),
                            ],
                          ),
                        );
                        if (ok == true) d.reference.delete();
                      },
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      );
}

class ProductForm extends StatefulWidget {
  final String? id;
  final Map<String, dynamic>? data;
  const ProductForm({super.key, this.id, this.data});
  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  late final n = TextEditingController(text: widget.data?['name'] ?? '');
  late final d = TextEditingController(text: widget.data?['description'] ?? '');
  late final p = TextEditingController(text: '${widget.data?['price'] ?? ''}');
  late final s = TextEditingController(text: '${widget.data?['stock'] ?? 0}');
  late String tipo = widget.data?['type'] ?? 'comida';
  late bool visible = widget.data?['available'] != false;
  String? fotoUrl;
  File? nuevaFoto;
  bool guardando = false;

  @override
  void initState() {
    super.initState();
    fotoUrl = widget.data?['photoUrl'];
  }

  Future<void> _elegir() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 80,
    );
    if (x != null) setState(() => nuevaFoto = File(x.path));
  }

  Future<void> _guardar() async {
    if (n.text.trim().isEmpty) return snack(context, 'Falta el nombre.');
    setState(() => guardando = true);
    try {
      final ref = widget.id != null
          ? db.collection('menu').doc(widget.id)
          : db.collection('menu').doc();
      String? url = fotoUrl;
      if (nuevaFoto != null) {
        final sr = FirebaseStorage.instance.ref('menu_photos/${ref.id}.jpg');
        await sr.putFile(
            nuevaFoto!, SettableMetadata(contentType: 'image/jpeg'));
        url = await sr.getDownloadURL();
      }
      await ref.set({
        'name': n.text.trim(),
        'description': d.text.trim(),
        'price': double.tryParse(p.text) ?? 0,
        'type': tipo,
        'available': visible,
        'photoUrl': url,
        if (tipo == 'tienda') 'stock': int.tryParse(s.text) ?? 0,
      }, SetOptions(merge: true));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) snack(context, 'No se pudo guardar: $e');
      setState(() => guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(
              widget.id == null ? 'Nuevo producto' : 'Editar producto'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: nuevaFoto != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(nuevaFoto!,
                          width: 140, height: 140, fit: BoxFit.cover),
                    )
                  : foto(fotoUrl, size: 140),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: _elegir,
                  icon: const Icon(Icons.photo),
                  label: const Text('Foto (opcional)'),
                ),
                if (nuevaFoto != null || (fotoUrl ?? '').isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() {
                      nuevaFoto = null;
                      fotoUrl = null;
                    }),
                    child: const Text('Quitar'),
                  ),
              ],
            ),
            TextField(
                controller: n,
                decoration: const InputDecoration(labelText: 'Nombre')),
            TextField(
                controller: d,
                decoration: const InputDecoration(labelText: 'Descripción')),
            TextField(
              controller: p,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Precio'),
            ),
            DropdownButtonFormField<String>(
              value: tipo,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: const [
                DropdownMenuItem(
                    value: 'comida', child: Text('Comida (cocina)')),
                DropdownMenuItem(
                    value: 'tienda', child: Text('Tienda (con existencias)')),
              ],
              onChanged: (v) => setState(() => tipo = v!),
            ),
            if (tipo == 'tienda')
              TextField(
                controller: s,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Existencias'),
              ),
            SwitchListTile(
              title: const Text('Visible para clientes'),
              value: visible,
              onChanged: (v) => setState(() => visible = v),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: guardando ? null : _guardar,
              child: Text(guardando ? 'Guardando…' : 'Guardar'),
            ),
          ],
        ),
      );
}

// ============================================================================
// 5. CONFIGURACIÓN DE HORARIO DE SERVICIO
// ============================================================================
class HoursPage extends StatefulWidget {
  const HoursPage({super.key});
  @override
  State<HoursPage> createState() => _HoursPageState();
}

class _HoursPageState extends State<HoursPage> {
  String open = '08:00', close = '17:00';
  bool cerrado = false, cargado = false;

  @override
  void initState() {
    super.initState();
    db.doc('settings/horario').get().then((s) {
      final c = s.data() ?? {};
      setState(() {
        open = c['open'] ?? open;
        close = c['close'] ?? close;
        cerrado = c['manualClosed'] == true;
        cargado = true;
      });
    });
  }

  Future<void> _hora(bool esApertura) async {
    final cur = (esApertura ? open : close).split(':');
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(cur[0]),
        minute: int.parse(cur[1]),
      ),
    );
    if (t == null) return;
    final v =
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    setState(() => esApertura ? open = v : close = v);
  }

  @override
  Widget build(BuildContext context) => !cargado
      ? const Center(child: CircularProgressIndicator())
      : ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              title: const Text('Abre'),
              trailing: Text(open),
              onTap: () => _hora(true),
            ),
            ListTile(
              title: const Text('Cierra'),
              trailing: Text(close),
              onTap: () => _hora(false),
            ),
            SwitchListTile(
              title: const Text('Cerrar pedidos por hoy'),
              value: cerrado,
              onChanged: (v) => setState(() => cerrado = v),
            ),
            FilledButton(
              onPressed: () async {
                final email =
                    FirebaseAuth.instance.currentUser?.email ?? 'Admin';
                await db.doc('settings/horario').set(
                  {'open': open, 'close': close, 'manualClosed': cerrado},
                  SetOptions(merge: true),
                );
                await db
                    .collection('settings')
                    .doc('horario')
                    .collection('bitacora')
                    .add({
                  'openedAt': FieldValue.serverTimestamp(),
                  'closedAt':
                      cerrado ? FieldValue.serverTimestamp() : null,
                  'openedBy': email,
                  if (cerrado) 'closedBy': email,
                });
                if (context.mounted) snack(context, 'Horario guardado.');
              },
              child: const Text('Guardar horario'),
            ),
          ],
        );
}