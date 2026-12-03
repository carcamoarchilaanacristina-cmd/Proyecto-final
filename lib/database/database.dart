import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class FiadoDatabase {
  Database? _database;

  Future<Database> open() async {
    if (_database != null) return _database!;

    final folder = await getDatabasesPath();
    final path = join(folder, 'fiados.db');

    _database = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        // Activa las llaves foráneas (para el borrado en cascada)
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE clientes('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'nombre TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE fiados('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'cliente_id INTEGER NOT NULL, '
          'producto TEXT NOT NULL, '
          'monto REAL NOT NULL, '
          'fecha TEXT NOT NULL, '
          'foto TEXT, '
          'FOREIGN KEY(cliente_id) REFERENCES clientes(id) ON DELETE CASCADE)',
        );
        await db.execute(
          'CREATE TABLE abonos('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'cliente_id INTEGER NOT NULL, '
          'monto REAL NOT NULL, '
          'fecha TEXT NOT NULL, '
          'FOREIGN KEY(cliente_id) REFERENCES clientes(id) ON DELETE CASCADE)',
        );
      },
    );
    return _database!;
  }

  // ---------- Clientes ----------
  /// Guarda el cliente y devuelve su id (se usa para anotarle el fiado).
  Future<int> insertCliente(String nombre) async {
    final db = await open();
    return await db.insert('clientes', {'nombre': nombre});
  }

  /// Devuelve los clientes con su saldo (fiados - abonos).
  /// El que más debe aparece primero.
  Future<List<Map<String, dynamic>>> getClientes() async {
    final db = await open();
    final filas = await db.rawQuery(
      'SELECT c.id, c.nombre, '
      'COALESCE((SELECT SUM(f.monto) FROM fiados f WHERE f.cliente_id = c.id), 0) AS total_fiado, '
      'COALESCE((SELECT SUM(a.monto) FROM abonos a WHERE a.cliente_id = c.id), 0) AS total_abonos '
      'FROM clientes c',
    );

    final lista = filas.map((f) {
      final saldo =
          (f['total_fiado'] as num).toDouble() - (f['total_abonos'] as num).toDouble();
      return <String, dynamic>{
        'id': f['id'],
        'nombre': f['nombre'],
        'saldo': saldo.abs() < 0.005 ? 0.0 : saldo,
      };
    }).toList();

    lista.sort((a, b) => (b['saldo'] as double).compareTo(a['saldo'] as double));
    return lista;
  }

  Future<void> deleteCliente(int id) async {
    final db = await open();
    await db.delete('clientes', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Fiados ----------
  Future<void> insertFiado(
      int clienteId, String producto, double monto, String? foto) async {
    final db = await open();
    await db.insert('fiados', {
      'cliente_id': clienteId,
      'producto': producto,
      'monto': monto,
      'fecha': DateTime.now().toIso8601String(),
      'foto': foto,
    });
  }

  Future<List<Map<String, dynamic>>> getFiados(int clienteId) async {
    final db = await open();
    return await db.query('fiados',
        where: 'cliente_id = ?', whereArgs: [clienteId], orderBy: 'id DESC');
  }

  Future<void> deleteFiado(int id) async {
    final db = await open();
    await db.delete('fiados', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Abonos ----------
  Future<void> insertAbono(int clienteId, double monto) async {
    final db = await open();
    await db.insert('abonos', {
      'cliente_id': clienteId,
      'monto': monto,
      'fecha': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getAbonos(int clienteId) async {
    final db = await open();
    return await db.query('abonos',
        where: 'cliente_id = ?', whereArgs: [clienteId], orderBy: 'id DESC');
  }

  Future<void> deleteAbono(int id) async {
    final db = await open();
    await db.delete('abonos', where: 'id = ?', whereArgs: [id]);
  }
}