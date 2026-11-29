import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class Foto {
  static final _picker = ImagePicker();

  /// Abre la cámara (aquí Android pide el permiso la primera vez).
  /// Copia la foto a una carpeta permanente de la app y devuelve su ruta.
  /// Devuelve null si el usuario cancela.
  static Future<String?> tomar() async {
    final XFile? foto = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );
    if (foto == null) return null;

    final carpeta = await getApplicationDocumentsDirectory();
    final nombre =
        '${DateTime.now().millisecondsSinceEpoch}${p.extension(foto.path)}';
    final destino = p.join(carpeta.path, nombre);
    await File(foto.path).copy(destino);
    return destino;
  }
}

/// Miniatura de la foto; al tocarla se ve en grande.
Widget miniatura(BuildContext context, String? ruta) {
  if (ruta == null) {
    return CircleAvatar(
      backgroundColor: Colors.teal.shade50,
      child: const Icon(Icons.shopping_basket, color: Colors.teal),
    );
  }
  return GestureDetector(
    onTap: () => showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Image.file(
          File(ruta),
          errorBuilder: (context, error, stack) => const Padding(
            padding: EdgeInsets.all(24),
            child: Text('No se encontró la foto'),
          ),
        ),
      ),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.file(
        File(ruta),
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => const Icon(Icons.broken_image),
      ),
    ),
  );
}