import 'package:flutter/material.dart';
import '../database/database.dart';
import '../utils/formato.dart';
import 'cliente.dart';
import 'detalle.dart';
import 'fiado.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final db = FiadoDatabase();
  List<Map<String, dynamic>> clientes = [];
  String busqueda = '';

  // Colores para los círculos con la inicial de cada cliente
  static const colores = [
    Colors.teal,
    Colors.indigo,
    Colors.orange,
    Colors.pink,
    Colors.purple,
    Colors.brown,
  ];

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    final data = await db.getClientes();
    if (!mounted) return;
    setState(() {
      clientes = data;
    });
  }

  // Abre otra pantalla y, al volver, recarga la lista
  Future<void> abrir(Widget pantalla) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => pantalla),
    );
    cargar();
  }

  // Agregar cliente: al guardarlo se abre directo la pantalla de Anotar fiado
  Future<void> nuevoCliente() async {
    final id = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (context) => const ClienteForm()),
    );

    if (id != null) {
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => FiadoForm(clienteId: id)),
      );
    }
    cargar();
  }

  Widget dato(IconData icono, String texto) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, color: Colors.white70, size: 16),
        const SizedBox(width: 4),
        Text(texto, style: const TextStyle(color: Colors.white70)),
      ],
    );
  }

  Widget etiquetaSaldo(double saldo) {
    final debe = saldo > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: debe ? Colors.red.shade50 : Colors.green.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        debe ? lempiras(saldo) : 'Al día',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: debe ? Colors.red.shade700 : Colors.green.shade700,
        ),
      ),
    );
  }

  Widget vacio() {
    final sinClientes = clientes.isEmpty;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            sinClientes ? Icons.menu_book : Icons.search_off,
            size: 72,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            sinClientes ? 'Aún no hay clientes' : 'Sin resultados',
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
          ),
          if (sinClientes)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Toca "Cliente" para agregar el primero',
                style: TextStyle(color: Colors.grey.shade500),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final porCobrar =
        clientes.fold<double>(0, (suma, c) => suma + (c['saldo'] as double));
    final deudores = clientes.where((c) => (c['saldo'] as double) > 0).toList();
    final topDeudores = deudores.take(3).toList();
    final lista = clientes
        .where((c) => (c['nombre'] as String)
            .toLowerCase()
            .contains(busqueda.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF00796B),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: const Icon(Icons.menu_book),
        title: const Text('Libreta de fiados'),
      ),
      body: Column(
        children: [
          // Resumen
          Container(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total por cobrar',
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 4),
                Text(
                  lempiras(porCobrar),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    dato(Icons.people, '${clientes.length} clientes'),
                    const SizedBox(width: 16),
                    dato(Icons.warning_amber, '${deudores.length} con deuda'),
                  ],
                ),
                if (topDeudores.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Text('Los que más deben',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final c in topDeudores)
                        Chip(
                          backgroundColor: Colors.white,
                          side: BorderSide.none,
                          label: Text(
                            '${c['nombre']} · ${lempiras(c['saldo'] as double)}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Buscador
          if (clientes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                onChanged: (valor) {
                  setState(() {
                    busqueda = valor;
                  });
                },
                decoration: decoracion('Buscar cliente', Icons.search),
              ),
            ),

          // Lista de clientes
          Expanded(
            child: lista.isEmpty
                ? vacio()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                    itemCount: lista.length,
                    itemBuilder: (context, index) {
                      final c = lista[index];
                      final saldo = c['saldo'] as double;
                      final nombre = c['nombre'] as String;
                      final color = colores[(c['id'] as int) % colores.length];

                      return Card(
                        elevation: 0,
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          leading: CircleAvatar(
                            radius: 22,
                            backgroundColor: color,
                            foregroundColor: Colors.white,
                            child: Text(
                              nombre[0].toUpperCase(),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(nombre,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          trailing: etiquetaSaldo(saldo),
                          onTap: () => abrir(Detalle(
                            clienteId: c['id'] as int,
                            nombre: nombre,
                          )),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: nuevoCliente,
        backgroundColor: const Color(0xFF00796B),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('Agregar Cliente'),
      ),
    );
  }
}