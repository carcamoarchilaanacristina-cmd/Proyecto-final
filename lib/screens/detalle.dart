import 'package:flutter/material.dart';
import '../database/database.dart';
import '../utils/camara_helper.dart';
import '../utils/formato.dart';
import 'abono.dart';
import 'fiado.dart';

class Detalle extends StatefulWidget {
  final int clienteId;
  final String nombre;
  const Detalle({
    super.key,
    required this.clienteId,
    required this.nombre,
  });

  @override
  State<Detalle> createState() => _DetalleState();
}

class _DetalleState extends State<Detalle> {
  final db = FiadoDatabase();
  List<Map<String, dynamic>> fiados = [];
  List<Map<String, dynamic>> abonos = [];

  double get totalFiado =>
      fiados.fold<double>(0, (s, f) => s + (f['monto'] as num).toDouble());

  double get totalAbonos =>
      abonos.fold<double>(0, (s, a) => s + (a['monto'] as num).toDouble());

  double get saldo {
    final s = totalFiado - totalAbonos;
    return s.abs() < 0.005 ? 0.0 : s;
  }

  double get progreso {
    if (totalFiado == 0) return 0.0;
    return (totalAbonos / totalFiado).clamp(0.0, 1.0).toDouble();
  }

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    final f = await db.getFiados(widget.clienteId);
    final a = await db.getAbonos(widget.clienteId);
    if (!mounted) return;
    setState(() {
      fiados = f;
      abonos = a;
    });
  }

  Future<void> ir(Widget pantalla) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => pantalla),
    );
    cargar();
  }

  // Pregunta "¿seguro?" antes de borrar algo
  Future<void> confirmar(String texto, Future<void> Function() accion) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(texto),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true) await accion();
  }

  Widget encabezado() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF00796B), Color(0xFF26A69A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white,
            child: Text(
              widget.nombre[0].toUpperCase(),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00796B),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.nombre,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          const Text('Saldo pendiente',
              style: TextStyle(color: Colors.white70)),
          Text(
            lempiras(saldo),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progreso,
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${(progreso * 100).round()}% pagado',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget titulo(IconData icono, String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(
        children: [
          Icon(icono, size: 20, color: const Color(0xFF00796B)),
          const SizedBox(width: 8),
          Text(
            texto,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget itemFiado(Map<String, dynamic> f) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: miniatura(context, f['foto'] as String?),
        title: Text(f['producto'] as String,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(fecha(f['fecha'] as String)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              lempiras(f['monto'] as num),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.red.shade700,
              ),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.grey.shade600),
              onPressed: () => confirmar('¿Eliminar este fiado?', () async {
                await db.deleteFiado(f['id'] as int);
                cargar();
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget itemAbono(Map<String, dynamic> a) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade50,
          child: Icon(Icons.payments, color: Colors.green.shade700),
        ),
        title: Text(
          lempiras(a['monto'] as num),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green.shade700,
          ),
        ),
        subtitle: Text(fecha(a['fecha'] as String)),
        trailing: IconButton(
          icon: Icon(Icons.delete_outline, color: Colors.grey.shade600),
          onPressed: () => confirmar('¿Eliminar este abono?', () async {
            await db.deleteAbono(a['id'] as int);
            cargar();
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF00796B),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Detalle del cliente'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => confirmar(
              '¿Eliminar este cliente y todo su historial?',
              () async {
                await db.deleteCliente(widget.clienteId);
                if (!mounted) return;
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          encabezado(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => ir(FiadoForm(
                          clienteId: widget.clienteId,
                          nombre: widget.nombre,
                        )),
                        icon: const Icon(Icons.add_shopping_cart),
                        label: const Text('Anotar fiado'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          if (saldo <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Este cliente no tiene saldo pendiente'),
                              ),
                            );
                            return;
                          }
                          ir(AbonoForm(
                              clienteId: widget.clienteId, saldo: saldo));
                        },
                        icon: const Icon(Icons.payments),
                        label: const Text('Abonar'),
                      ),
                    ),
                  ],
                ),

                titulo(Icons.receipt_long, 'Fiados'),
                if (fiados.isEmpty)
                  Text('Sin fiados',
                      style: TextStyle(color: Colors.grey.shade600)),
                for (final f in fiados) itemFiado(f),

                titulo(Icons.savings, 'Abonos'),
                if (abonos.isEmpty)
                  Text('Sin abonos',
                      style: TextStyle(color: Colors.grey.shade600)),
                for (final a in abonos) itemAbono(a),
              ],
            ),
          ),
        ],
      ),
    );
  }
}