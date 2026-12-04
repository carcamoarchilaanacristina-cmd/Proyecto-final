import 'dart:io';
import 'package:flutter/material.dart';
import '../database/database.dart';
import '../utils/camara_helper.dart';
import '../utils/formato.dart';

class FiadoForm extends StatefulWidget {
  final int clienteId;
  final String? nombre;
  const FiadoForm({super.key, required this.clienteId, this.nombre});

  @override
  State<FiadoForm> createState() => _FiadoFormState();
}

class _FiadoFormState extends State<FiadoForm> {
  final _formKey = GlobalKey<FormState>();
  final _producto = TextEditingController();
  final _monto = TextEditingController();
  final db = FiadoDatabase();
  String? foto;

  @override
  void dispose() {
    _producto.dispose();
    _monto.dispose();
    super.dispose();
  }

  // BOTÓN DE CÁMARA
  Future<void> tomarFoto() async {
    try {
      final ruta = await Foto.tomar();
      if (!mounted) return;
      if (ruta != null) {
        setState(() {
          foto = ruta;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo usar la cámara. Revisa el permiso.'),
        ),
      );
    }
  }

  Future<void> guardar() async {
    if (!_formKey.currentState!.validate()) return;

    await db.insertFiado(
      widget.clienteId,
      _producto.text.trim(),
      parseMonto(_monto.text)!,
      foto,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fiado guardado')),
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
        title: const Text('Anotar fiado'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (widget.nombre != null) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person, color: Color(0xFF00796B)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Cliente: ${widget.nombre}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _monto,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: decoracion('Monto de la deuda (L)', Icons.attach_money),
                validator: (v) {
                  final m = parseMonto(v);
                  if (m == null) return 'Escribe un número válido';
                  if (m <= 0) return 'El monto debe ser mayor a 0';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _producto,
                textCapitalization: TextCapitalization.sentences,
                decoration: decoracion('Producto(s)', Icons.shopping_basket),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Escribe qué se fió'
                    : null,
              ),
              const SizedBox(height: 20),

              // Vista previa de la foto
              Container(
                height: 190,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: foto == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.photo_camera_outlined,
                              size: 48, color: Colors.grey.shade400),
                          const SizedBox(height: 8),
                          Text('Sin foto',
                              style: TextStyle(color: Colors.grey.shade500)),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          File(foto!),
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: tomarFoto,
                icon: const Icon(Icons.camera_alt),
                label: Text(foto == null
                    ? 'Tomar foto (libreta o producto)'
                    : 'Tomar otra foto'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: guardar,
                  icon: const Icon(Icons.check),
                  label: const Text('Guardar fiado'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}