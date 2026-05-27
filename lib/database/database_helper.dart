import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/tipo_tarefa.dart';
import '../models/tarefa.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'tarefas.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<List<Map<String, dynamic>>> getTarefasComTipo() async {
    Database db = await database;
    return await db.rawQuery('''
    SELECT 
      tarefas.id,
      tarefas.descricao,
      tarefas.dataHoraInicio,
      tarefas.dataHoraTermino,
      tarefas.observacao,
      tarefas.tipoTarefaId,
      tipos_tarefa.nome as tipoNome
    FROM tarefas
    LEFT JOIN tipos_tarefa ON tarefas.tipoTarefaId = tipos_tarefa.id
    ORDER BY tarefas.dataHoraInicio DESC
  ''');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tipos_tarefa (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL
      )
    ''');

    // Tabela de tarefas
    await db.execute('''
      CREATE TABLE tarefas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        descricao TEXT NOT NULL,
        dataHoraInicio TEXT NOT NULL,
        dataHoraTermino TEXT NOT NULL,
        observacao TEXT,
        tipoTarefaId INTEGER,
        FOREIGN KEY (tipoTarefaId) REFERENCES tipos_tarefa (id) ON DELETE SET NULL
      )
    ''');
  }

  Future<int> insertTipo(TipoTarefa tipo) async {
    Database db = await database;
    return await db.insert('tipos_tarefa', tipo.toMap());
  }

  Future<int> updateTipo(TipoTarefa tipo) async {
    Database db = await database;
    return await db.update(
      'tipos_tarefa',
      tipo.toMap(),
      where: 'id = ?',
      whereArgs: [tipo.id],
    );
  }

  Future<int> deleteTipo(int id) async {
    Database db = await database;
    await db.update(
      'tarefas',
      {'tipoTarefaId': null},
      where: 'tipoTarefaId = ?',
      whereArgs: [id],
    );
    return await db.delete(
      'tipos_tarefa',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<TipoTarefa>> getTipos() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tipos_tarefa');
    return List.generate(maps.length, (i) => TipoTarefa.fromMap(maps[i]));
  }

  Future<int> insertTarefa(Tarefa tarefa) async {
    Database db = await database;
    return await db.insert('tarefas', tarefa.toMap());
  }

  Future<int> updateTarefa(Tarefa tarefa) async {
    Database db = await database;
    return await db.update(
      'tarefas',
      tarefa.toMap(),
      where: 'id = ?',
      whereArgs: [tarefa.id],
    );
  }

  Future<int> deleteTarefa(int id) async {
    Database db = await database;
    return await db.delete(
      'tarefas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Tarefa>> getTarefas() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tarefas');
    return List.generate(maps.length, (i) => Tarefa.fromMap(maps[i]));
  }

  Future<List<Tarefa>> getTarefasByTipo(int tipoId) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tarefas',
      where: 'tipoTarefaId = ?',
      whereArgs: [tipoId],
    );
    return List.generate(maps.length, (i) => Tarefa.fromMap(maps[i]));
  }
}