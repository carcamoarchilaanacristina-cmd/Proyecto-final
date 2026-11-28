import 'package:flutter/material.dart';
import '../database/database.dart';
import '../utils/formato.dart';

class AbonoForm extends StatefulWidget {
  final int clienteId;
  final double saldo;
  const AbonoForm({super.key, required this.clienteId, required this.saldo});

  @override
  State<AbonoForm> createState() => _AbonoFormState();
}

class _AbonoFormState extends State<AbonoForm> {
  final _formKey = GlobalKey<FormState>();
  final _monto = TextEditingController();
  final db = FiadoDatabase();

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  Future<void> guardar() async {
    if (!_formKey.currentState!.validate()) return;

    await db.insertAbono(widget.clienteId, parseMonto(_monto.text)!);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Abono guardado')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF00796B),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('Registrar abono'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Saldo pendiente
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text('Saldo pendiente'),
                    const SizedBox(height: 4),
                    Text(
                      lempiras(widget.saldo),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00796B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _monto,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: decoracion('Monto del abono (L)', Icons.payments),
                validator: (v) {
                  final m = parseMonto(v);
                  if (m == null) return 'Escribe un número válido';
                  if (m <= 0) return 'El abono debe ser mayor a 0';
                  if (m > widget.saldo + 0.001) {
                    return 'No puede ser mayor al saldo (${lempiras(widget.saldo)})';
                  }
                  return null;
                },
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    _monto.text = widget.saldo.toStringAsFixed(2);
                  },
                  icon: const Icon(Icons.done_all),
                  label: const Text('Pagar todo'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: guardar,
                  icon: const Icon(Icons.check),
                  label: const Text('Guardar abono'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}