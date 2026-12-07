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
  final GlobalKey _keyTickets = GlobalKey();
  final GlobalKey _keyHorarios = GlobalKey();
  final GlobalKey _keyAyuda = GlobalKey();

  BuildContext? _showCaseContext;

  @override
  void initState() {
    super.initState();
    _iniciarTourEmpleado();
  }

  Future<void> _iniciarTourEmpleado() async {
    final prefs = await SharedPreferences.getInstance();
    final visto = prefs.getBool('employee_tour_v2_visto') ?? false;
    if (!visto && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_showCaseContext != null) {
          ShowCaseWidget.of(_showCaseContext!).startShowCase([
            _keyActivos,
            _keyMenuLectura,
            _keyTickets,
            _keyHorarios,
            _keyAyuda,
          ]);
        }
      });
      await prefs.setBool('employee_tour_v2_visto', true);
    }
  }

  void _repetirTour() {
    if (_showCaseContext != null) {
      ShowCaseWidget.of(_showCaseContext!).startShowCase([
        _keyActivos,
        _keyMenuLectura,
        _keyTickets,
        _keyHorarios,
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
                      'Toca aquí si necesitas volver a ver cómo operar el panel.',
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
                    const EmployeeTicketsPage(),
                    const EmployeeHoursLogPage(),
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
                    title: 'Pedidos y Chat',
                    description:
                        'Marca las fases del pedido, revisa saturación y chatea con el cliente.',
                    child: const Icon(Icons.receipt_long),
                  ),
                  label: 'Pedidos',
                ),
                NavigationDestination(
                  icon: Showcase(
                    key: _keyMenuLectura,
                    title: 'Consulta de menú',
                    description:
                        'Revisa precios y existencias en tienda (solo lectura).',
                    child: const Icon(Icons.menu_book),
                  ),
                  label: 'Menú',
                ),
                NavigationDestination(
                  icon: Showcase(
                    key: _keyTickets,
                    title: 'Tickets y Ventas',
                    description:
                        'Consulta el total de ventas registradas y el detalle de cada ticket.',
                    child: const Icon(Icons.point_of_sale),
                  ),
                  label: 'Tickets',
                ),
                NavigationDestination(
                  icon: Showcase(
                    key: _keyHorarios,
                    title: 'Bitácora de Horas',
                    description:
                        'Registra y consulta las horas en que abrió y cerró la cafetería.',
                    child: const Icon(Icons.access_time_filled),
                  ),
                  label: 'Horarios',
                ),
              ],
            ),
          );
        },
      );
}

// ============================================================================
// 1. PEDIDOS EN CURSO + INDICADOR DE SATURACIÓN + FASES + CHAT CON CLIENTE
// ============================================================================
class EmployeeOrdersPage extends StatefulWidget {
  const EmployeeOrdersPage({super.key});
  @override
  State<EmployeeOrdersPage> createState() => _EmployeeOrdersPageState();
}

class _EmployeeOrdersPageState extends State<EmployeeOrdersPage> {
  String filtro = 'todos';
  static const int umbralSaturacion = 5;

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

  Widget _barraFases(String statusActual) {
    final idxActual = flujo.indexOf(statusActual);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: List.generate(flujo.length, (index) {
          final fase = flujo[index];
          final completado = index <= idxActual;
          final etiquetasCortas = {
            'recibido': 'Recibido',
            'preparando': 'Preparando',
            'listo': 'Listo',
            'entregado': 'Entregado',
          };
          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    if (index > 0)
                      Expanded(
                        child: Container(
                          height: 3,
                          color: completado ? Colors.brown : Colors.grey.shade300,
                        ),
                      ),
                    CircleAvatar(
                      radius: 11,
                      backgroundColor:
                          completado ? Colors.brown : Colors.grey.shade300,
                      child: Icon(
                        completado ? Icons.check : Icons.circle,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                    if (index < flujo.length - 1)
                      Expanded(
                        child: Container(
                          height: 3,
                          color: index < idxActual
                              ? Colors.brown
                              : Colors.grey.shade300,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  etiquetasCortas[fase] ?? fase,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                        completado ? FontWeight.bold : FontWeight.normal,
                    color: completado ? Colors.brown : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  void _abrirChatPedido(BuildContext context, String orderId, String cliente) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => OrderChatSheet(orderId: orderId, clientName: cliente),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: db.doc('settings/horario').snapshots(),
      builder: (context, cfgSnap) {
        final cfg = (cfgSnap.data?.data() as Map<String, dynamic>?) ?? {};
        final saturadoManual = cfg['saturated'] == true;

        return StreamBuilder<QuerySnapshot>(
          stream: db
              .collection('orders')
              .orderBy('createdAt', descending: false)
              .limit(100)
              .snapshots(),
          builder: (c, s) {
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final todosActivos = s.data!.docs.where((d) {
              final data = d.data() as Map<String, dynamic>;
              final st = (data['status'] ?? '').toString();
              return ['recibido', 'preparando', 'listo'].contains(st);
            }).toList();

            final saturadoAuto = todosActivos.length >= umbralSaturacion;
            final estaSaturado = saturadoManual || saturadoAuto;

            final filtrados = todosActivos.where((d) {
              if (filtro == 'todos') return true;
              final data = d.data() as Map<String, dynamic>;
              return data['status'] == filtro;
            }).toList();

            return Column(
              children: [
                // Banner dinámico de saturación de barra
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(10, 4, 10, 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: estaSaturado
                        ? Colors.deepOrange.withOpacity(0.15)
                        : Colors.teal.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: estaSaturado ? Colors.deepOrange : Colors.teal,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        estaSaturado
                            ? Icons.warning_amber_rounded
                            : Icons.speed,
                        color: estaSaturado ? Colors.deepOrange : Colors.teal,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              estaSaturado
                                  ? '🔥 SERVICIO SATURADO (${todosActivos.length} pedidos en cola)'
                                  : '✅ Flujo normal (${todosActivos.length} pedidos activos)',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: estaSaturado
                                    ? Colors.deepOrange.shade900
                                    : Colors.teal.shade900,
                              ),
                            ),
                            Text(
                              estaSaturado
                                  ? 'Tiempo estimado de entrega elevado. Avisa al cliente si hay demora.'
                                  : 'La cocina opera a ritmo normal.',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: saturadoManual,
                        activeColor: Colors.deepOrange,
                        onChanged: (val) async {
                          await db.doc('settings/horario').set(
                            {'saturated': val},
                            SetOptions(merge: true),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Filtros por fase
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Row(
                    children: [
                      for (final item in [
                        ('todos', 'Todos (${todosActivos.length})'),
                        ('recibido', 'Nuevos'),
                        ('preparando', 'Preparando'),
                        ('listo', 'Listos'),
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

                // Lista de pedidos activos
                Expanded(
                  child: filtrados.isEmpty
                      ? const Center(
                          child: Text(
                            'No hay pedidos pendientes en esta sección.',
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(10),
                          itemCount: filtrados.length,
                          itemBuilder: (_, idx) {
                            final d = filtrados[idx];
                            final o = d.data() as Map<String, dynamic>;
                            final st = o['status'] as String;
                            final nx = flujo[flujo.indexOf(st) + 1];
                            final etiqueta = {
                              'preparando': 'Aceptar y preparar',
                              'listo': 'Marcar como listo',
                              'entregado': 'Confirmar entrega',
                            }[nx]!;
                            final clienteNombre =
                                (o['name'] ?? 'Cliente').toString();

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '#${d.id.substring(d.id.length - 4).toUpperCase()} · $clienteNombre',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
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

                                    // Indicador visual de fases
                                    _barraFases(st),
                                    const Divider(),

                                    Text(
                                      (o['items'] as List)
                                          .map((x) =>
                                              '• ${x['qty']}× ${x['name']}${x['type'] == 'tienda' ? ' 🛍️' : ''}')
                                          .join('\n'),
                                      style: const TextStyle(fontSize: 15),
                                    ),
                                    if ((o['notes'] ?? '')
                                        .toString()
                                        .trim()
                                        .isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          'Nota del cliente: ${o['notes']}',
                                          style: TextStyle(
                                            color: Colors.amber.shade900,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Total: ${money(o['total'] ?? 0)}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        OutlinedButton.icon(
                                          icon: const Icon(
                                            Icons.chat_bubble_outline,
                                            size: 18,
                                          ),
                                          label: const Text('Chat con cliente'),
                                          onPressed: () => _abrirChatPedido(
                                            context,
                                            d.id,
                                            clienteNombre,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        if (st == 'recibido')
                                          TextButton.icon(
                                            icon: const Icon(Icons.close,
                                                size: 18),
                                            label: const Text('Rechazar'),
                                            onPressed: () async {
                                              final motivoCtrl =
                                                  TextEditingController(
                                                text: 'Sin stock en barra',
                                              );
                                              final ok = await showDialog<bool>(
                                                context: context,
                                                builder: (x) => AlertDialog(
                                                  title: const Text(
                                                      '¿Rechazar pedido?'),
                                                  content: TextField(
                                                    controller: motivoCtrl,
                                                    decoration:
                                                        const InputDecoration(
                                                      labelText:
                                                          'Motivo de cancelación',
                                                      border:
                                                          OutlineInputBorder(),
                                                    ),
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              x, false),
                                                      child:
                                                          const Text('Volver'),
                                                    ),
                                                    FilledButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              x, true),
                                                      child: const Text(
                                                          'Rechazar'),
                                                    ),
                                                  ],
                                                ),
                                              );
                                              if (ok == true) {
                                                await d.reference.update({
                                                  'status': 'cancelado',
                                                  'motivo': motivoCtrl.text
                                                          .trim()
                                                          .isEmpty
                                                      ? 'Rechazado en barra'
                                                      : motivoCtrl.text.trim(),
                                                  'updatedBy': FirebaseAuth
                                                      .instance
                                                      .currentUser
                                                      ?.email,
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
                                              'updatedBy': FirebaseAuth.instance
                                                  .currentUser?.email,
                                              if (nx == 'entregado')
                                                'deliveredAt': FieldValue
                                                    .serverTimestamp(),
                                            });
                                            if (context.mounted) {
                                              snack(
                                                context,
                                                'Pedido actualizado a ${estados[nx]}.',
                                              );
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
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ============================================================================
// CHAT EN VIVO POR PEDIDO (orders/{orderId}/chat)
// ============================================================================
class OrderChatSheet extends StatefulWidget {
  final String orderId;
  final String clientName;
  const OrderChatSheet({
    super.key,
    required this.orderId,
    required this.clientName,
  });

  @override
  State<OrderChatSheet> createState() => _OrderChatSheetState();
}

class _OrderChatSheetState extends State<OrderChatSheet> {
  final msgCtrl = TextEditingController();
  bool enviando = false;

  Future<void> _enviarMensaje([String? textoRapido]) async {
    final texto = (textoRapido ?? msgCtrl.text).trim();
    if (texto.isEmpty || enviando) return;

    setState(() => enviando = true);
    if (textoRapido == null) msgCtrl.clear();

    try {
      final user = FirebaseAuth.instance.currentUser;
      await db
          .collection('orders')
          .doc(widget.orderId)
          .collection('chat')
          .add({
        'text': texto,
        'senderId': user?.uid ?? '',
        'senderEmail': user?.email ?? 'Empleado',
        'senderRole': 'empleado',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final folio = widget.orderId.substring(widget.orderId.length - 4).toUpperCase();
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '💬 Chat Pedido #$folio · ${widget.clientName}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Mensajes rápidos para agilizar en barra
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  for (final rapida in [
                    '¿Con qué salsa o complemento lo deseas?',
                    'Tu pedido tardará 5 min extra por saturación.',
                    'Se terminó un ingrediente, ¿deseas cambiarlo?',
                    '¡Tu pedido ya está listo en barra!',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ActionChip(
                        label: Text(rapida, style: const TextStyle(fontSize: 12)),
                        onPressed: () => _enviarMensaje(rapida),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: db
                    .collection('orders')
                    .doc(widget.orderId)
                    .collection('chat')
                    .orderBy('createdAt', descending: false)
                    .snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snap.data!.docs;
                  if (docs.isEmpty) {
                    return const Center(
                      child: Text(
                        'Aún no hay mensajes. Escribe para aclarar dudas del pedido.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: docs.length,
                    itemBuilder: (_, idx) {
                      final m = docs[idx].data() as Map<String, dynamic>;
                      final esEmpleado = m['senderRole'] == 'empleado' ||
                          m['senderRole'] == 'staff';
                      return Align(
                        alignment: esEmpleado
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          constraints: const BoxConstraints(maxWidth: 280),
                          decoration: BoxDecoration(
                            color: esEmpleado
                                ? Colors.brown.shade700
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                esEmpleado ? 'Barra' : widget.clientName,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: esEmpleado
                                      ? Colors.amber.shade200
                                      : Colors.brown,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                (m['text'] ?? '').toString(),
                                style: TextStyle(
                                  color: esEmpleado
                                      ? Colors.white
                                      : Colors.black87,
                                ),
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
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: msgCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Escribe un mensaje al cliente...',
                        border: OutlineInputBorder(),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      onSubmitted: (_) => _enviarMensaje(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    icon: const Icon(Icons.send),
                    onPressed: () => _enviarMensaje(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 2. MENÚ (SOLO LECTURA)
// ============================================================================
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

// ============================================================================
// 3. TICKETS E HISTORIAL DE VENTAS REGISTRADAS
// ============================================================================
class EmployeeTicketsPage extends StatelessWidget {
  const EmployeeTicketsPage({super.key});

  String _formatearFecha(dynamic ts) {
    if (ts is! Timestamp) return 'Sin fecha';
    final dt = ts.toDate().toLocal();
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  void _verTicketDetalle(
    BuildContext context,
    String id,
    Map<String, dynamic> o,
  ) {
    final folio = id.substring(id.length - 4).toUpperCase();
    final items = (o['items'] as List?) ?? [];
    final esEntregado = o['status'] == 'entregado';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.receipt, color: Colors.brown),
            const SizedBox(width: 8),
            Text('Ticket #$folio'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'CAFETERÍA TESE\nComprobante de Venta',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(),
              Text('Cliente: ${o['name'] ?? 'Público general'}'),
              Text('Fecha: ${_formatearFecha(o['createdAt'])}'),
              Text('Estado: ${esEntregado ? 'PAGADO / ENTREGADO' : 'CANCELADO'}'),
              if (o['updatedBy'] != null)
                Text('Atendió: ${o['updatedBy']}',
                    style: const TextStyle(fontSize: 12)),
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
                    'TOTAL:',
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
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar ticket'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot>(
        stream: db
            .collection('orders')
            .orderBy('createdAt', descending: true)
            .limit(100)
            .snapshots(),
        builder: (c, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator());

          final cerrados = s.data!.docs.where((d) {
            final data = d.data() as Map<String, dynamic>;
            return ['entregado', 'cancelado'].contains(data['status']);
          }).toList();

          double totalVendido = 0;
          int ticketsPagados = 0;
          int ticketsCancelados = 0;

          for (final d in cerrados) {
            final o = d.data() as Map<String, dynamic>;
            if (o['status'] == 'entregado') {
              ticketsPagados++;
              totalVendido += ((o['total'] ?? 0) as num).toDouble();
            } else {
              ticketsCancelados++;
            }
          }

          return Column(
            children: [
              // Tarjeta de resumen de ventas registradas
              Card(
                margin: const EdgeInsets.all(10),
                color: Colors.brown.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text('Ventas registradas',
                              style: TextStyle(fontSize: 12)),
                          Text(
                            money(totalVendido),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: Colors.brown,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('Tickets pagados',
                              style: TextStyle(fontSize: 12)),
                          Text(
                            '$ticketsPagados',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('Cancelados',
                              style: TextStyle(fontSize: 12)),
                          Text(
                            '$ticketsCancelados',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: cerrados.isEmpty
                    ? const Center(
                        child: Text('Aún no hay tickets o ventas registradas.'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        itemCount: cerrados.length,
                        itemBuilder: (_, idx) {
                          final d = cerrados[idx];
                          final o = d.data() as Map<String, dynamic>;
                          final esEntregado = o['status'] == 'entregado';
                          final folio =
                              d.id.substring(d.id.length - 4).toUpperCase();

                          return Card(
                            child: ListTile(
                              onTap: () => _verTicketDetalle(context, d.id, o),
                              leading: Icon(
                                esEntregado
                                    ? Icons.receipt_long
                                    : Icons.cancel_outlined,
                                color: esEntregado ? Colors.green : Colors.red,
                              ),
                              title: Text(
                                'Ticket #$folio · ${o['name'] ?? 'Cliente'}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${_formatearFecha(o['createdAt'])}\n${(o['items'] as List).map((x) => '${x['qty']}× ${x['name']}').join(', ')}',
                              ),
                              isThreeLine: true,
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    money(o['total'] ?? 0),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: esEntregado
                                          ? Colors.black87
                                          : Colors.red,
                                    ),
                                  ),
                                  const Text(
                                    'Ver ticket',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.brown,
                                    ),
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

// ============================================================================
// 4. REGISTRO DE HORAS DE APERTURA Y CIERRE DE LA CAFETERÍA
// ============================================================================
class EmployeeHoursLogPage extends StatelessWidget {
  const EmployeeHoursLogPage({super.key});

  String _hora(dynamic ts) {
    if (ts is! Timestamp) return 'En curso (abierto)';
    final dt = ts.toDate().toLocal();
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m · $h:$min hrs';
  }

  String _duracion(dynamic inicio, dynamic fin) {
    if (inicio is! Timestamp) return '--';
    final ini = inicio.toDate();
    final end = fin is Timestamp ? fin.toDate() : DateTime.now();
    final diff = end.difference(ini);
    final horas = diff.inHours;
    final mins = diff.inMinutes.remainder(60);
    return '${horas}h ${mins}m';
  }

  Future<void> _registrarApertura(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    await db.doc('settings/horario').set(
      {'manualClosed': false},
      SetOptions(merge: true),
    );
    await db.collection('settings').doc('horario').collection('bitacora').add({
      'openedAt': FieldValue.serverTimestamp(),
      'closedAt': null,
      'openedBy': user?.email ?? 'Empleado',
      'closedBy': null,
    });
    if (context.mounted) {
      snack(context, '🟢 Apertura de cafetería registrada.');
    }
  }

  Future<void> _registrarCierre(
    BuildContext context,
    DocumentReference? turnoAbiertoRef,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    await db.doc('settings/horario').set(
      {'manualClosed': true},
      SetOptions(merge: true),
    );
    if (turnoAbiertoRef != null) {
      await turnoAbiertoRef.update({
        'closedAt': FieldValue.serverTimestamp(),
        'closedBy': user?.email ?? 'Empleado',
      });
    } else {
      await db.collection('settings').doc('horario').collection('bitacora').add({
        'openedAt': FieldValue.serverTimestamp(),
        'closedAt': FieldValue.serverTimestamp(),
        'openedBy': 'Sin registro previo',
        'closedBy': user?.email ?? 'Empleado',
      });
    }
    if (context.mounted) {
      snack(context, '🔴 Cierre de cafetería registrado.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: db
          .collection('settings')
          .doc('horario')
          .collection('bitacora')
          .orderBy('openedAt', descending: true)
          .limit(30)
          .snapshots(),
      builder: (context, snap) {
        final docs = snap.data?.docs ?? [];
        DocumentSnapshot? turnoAbierto;
        for (final d in docs) {
          final data = d.data() as Map<String, dynamic>;
          if (data['closedAt'] == null) {
            turnoAbierto = d;
            break;
          }
        }

        return Column(
          children: [
            Card(
              margin: const EdgeInsets.all(10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Control de Turno y Horario',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      turnoAbierto != null
                          ? 'Estado actual: 🟢 Cafetería ABIERTA'
                          : 'Estado actual: 🔴 Cafetería CERRADA',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: turnoAbierto != null ? Colors.green : Colors.red,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            icon: const Icon(Icons.lock_open),
                            label: const Text('Registrar Apertura'),
                            onPressed: turnoAbierto != null
                                ? null
                                : () => _registrarApertura(context),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.lock_outline),
                            label: const Text('Registrar Cierre'),
                            onPressed: () => _registrarCierre(
                              context,
                              turnoAbierto?.reference,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Historial de horas abierto / cerrado:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Expanded(
              child: !snap.hasData
                  ? const Center(child: CircularProgressIndicator())
                  : docs.isEmpty
                      ? const Center(
                          child: Text(
                            'No hay registros de apertura y cierre todavía.',
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(10),
                          itemCount: docs.length,
                          itemBuilder: (_, idx) {
                            final data =
                                docs[idx].data() as Map<String, dynamic>;
                            final abierto = data['closedAt'] == null;
                            return Card(
                              child: ListTile(
                                leading: Icon(
                                  abierto ? Icons.wb_sunny : Icons.nights_stay,
                                  color: abierto ? Colors.green : Colors.brown,
                                ),
                                title: Text(
                                  'Abrió: ${_hora(data['openedAt'])}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  'Cerró: ${_hora(data['closedAt'])}\nPor: ${data['openedBy'] ?? '-'}',
                                ),
                                isThreeLine: true,
                                trailing: Chip(
                                  label: Text(
                                    _duracion(
                                        data['openedAt'], data['closedAt']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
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