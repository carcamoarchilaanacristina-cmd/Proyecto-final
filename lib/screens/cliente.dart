import 'package:flutter/material.dart';
import '../database/database.dart';
import '../utils/formato.dart';

class ClienteForm extends StatefulWidget {
  const ClienteForm({super.key});

  @override
  State<ClienteForm> createState() => _ClienteFormState();
}

class _ClienteFormState extends State<ClienteForm> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final db = FiadoDatabase();

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final id = await db.insertCliente(_nombre.text.trim());

    if (!mounted) return;
    // Devuelve el id a Home, que abre la pantalla de Anotar fiado
    Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF00796B),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('Nuevo cliente'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Center(
                child: CircleAvatar(
                  radius: 38,
                  backgroundColor: Colors.teal.shade100,
                  child: const Icon(Icons.person_add,
                      size: 36, color: Color(0xFF00796B)),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nombre,
                textCapitalization: TextCapitalization.words,
                decoration: decoracion('Nombre', Icons.person),
                validator: (v) => (v == null || v.trim().length < 2)
                    ? 'Escribe el nombre (mínimo 2 letras)'
                    : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: guardar,
                  icon: const Icon(Icons.check),
                  label: const Text('Guardar cliente'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}