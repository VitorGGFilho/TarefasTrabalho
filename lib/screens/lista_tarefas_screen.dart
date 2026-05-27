import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/tarefa.dart';
import '../models/tipo_tarefa.dart';
import 'tarefa_form_screen.dart';

class ListaTarefasScreen extends StatefulWidget {
  @override
  _ListaTarefasScreenState createState() => _ListaTarefasScreenState();
}

class _ListaTarefasScreenState extends State<ListaTarefasScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  List<Tarefa> _tarefas = [];
  List<TipoTarefa> _tipos = [];

  @override
  void initState() {
    super.initState();
    _carregarTarefas();
  }

  Future<void> _carregarTarefas() async {
    final tarefas = await _db.getTarefas();
    final tipos = await _db.getTipos();

    setState(() {
      _tarefas = tarefas;
      _tipos = tipos;
    });
  }

  String _getNomeTipo(int? tipoId) {
    if (tipoId == null) return 'Sem tipo';
    final tipo = _tipos.firstWhere(
          (t) => t.id == tipoId,
      orElse: () => TipoTarefa(id: null, nome: 'Tipo não encontrado'),
    );
    return tipo.nome;
  }

  Future<void> _excluirTarefa(int id) async {
    await _db.deleteTarefa(id);
    _carregarTarefas();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tarefa excluída')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tarefas',
          style:
            TextStyle(color: Colors.white),
          ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: _tarefas.isEmpty
          ? Center(child: Text('Nenhuma tarefa cadastrada'))
          : ListView.builder(
        itemCount: _tarefas.length,
        itemBuilder: (context, index) {
          final tarefa = _tarefas[index];
          return Card(
            margin: EdgeInsets.all(8),
            child: ListTile(
              leading: Icon(Icons.task, color: Colors.deepPurple),
              title: Text(
                tarefa.descricao,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Início: ${tarefa.dataHoraInicio}'),
                  Text('Término: ${tarefa.dataHoraTermino}'),
                  Text('Tipo: ${_getNomeTipo(tarefa.tipoTarefaId)}'),
                  if (tarefa.observacao.isNotEmpty)
                    Text('Obs: ${tarefa.observacao}'),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit, color: Colors.blue),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TarefaFormScreen(tarefa: tarefa),
                        ),
                      );
                      if (result == true) _carregarTarefas();
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('Confirmar exclusão'),
                          content: Text('Excluir esta tarefa?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text('Cancelar'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _excluirTarefa(tarefa.id!);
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
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => TarefaFormScreen()),
          );
          if (result == true) _carregarTarefas();
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white
      ),
    );
  }
}