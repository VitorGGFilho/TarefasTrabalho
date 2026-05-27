import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/tipo_tarefa.dart';
import 'tipo_form_screen.dart';

class ListaTiposScreen extends StatefulWidget {
  @override
  _ListaTiposScreenState createState() => _ListaTiposScreenState();
}

class _ListaTiposScreenState extends State<ListaTiposScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  List<TipoTarefa> _tipos = [];

  @override
  void initState() {
    super.initState();
    _carregarTipos();
  }

  Future<void> _carregarTipos() async {
    final tipos = await _db.getTipos();
    setState(() {
      _tipos = tipos;
    });
  }

  Future<void> _excluirTipo(int id) async {
    await _db.deleteTipo(id);
    _carregarTipos();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tipo excluído com sucesso')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tipos de Tarefa',
          style:
            TextStyle(color: Colors.white),
          ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: _tipos.isEmpty
          ? Center(child: Text('Nenhum tipo cadastrado'))
          : ListView.builder(
        itemCount: _tipos.length,
        itemBuilder: (context, index) {
          final tipo = _tipos[index];
          return ListTile(
            leading: Icon(Icons.category),
            title: Text(tipo.nome),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit, color: Colors.blue),
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TipoFormScreen(tipo: tipo),
                      ),
                    );
                    if (result == true) _carregarTipos();
                  },
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text('Confirmar exclusão'),
                        content: Text('Excluir "${tipo.nome}"?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _excluirTipo(tipo.id!);
                            },
                            child: Text('Excluir',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => TipoFormScreen()),
          );
          if (result == true) _carregarTipos();
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white
      ),
    );
  }
}