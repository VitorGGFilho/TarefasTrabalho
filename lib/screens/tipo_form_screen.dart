import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/tipo_tarefa.dart';

class TipoFormScreen extends StatefulWidget {
  final TipoTarefa? tipo;

  TipoFormScreen({this.tipo});

  @override
  _TipoFormScreenState createState() => _TipoFormScreenState();
}

class _TipoFormScreenState extends State<TipoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomeController;
  final DatabaseHelper _db = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.tipo?.nome ?? '');
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_formKey.currentState!.validate()) {
      final tipo = TipoTarefa(
        id: widget.tipo?.id,
        nome: _nomeController.text,
      );
      if (widget.tipo == null) {
        await _db.insertTipo(tipo);
      } else {
        await _db.updateTipo(tipo);
      }
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tipo == null ? 'Novo Tipo' : 'Editar Tipo',
          style:
            TextStyle(color: Colors.white),
          ),
        backgroundColor: Colors.deepPurple,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomeController,
                decoration: InputDecoration(
                  labelText: 'Nome do Tipo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Informe o nome do tipo';
                  }
                  return null;
                },
              ),
              SizedBox(height: 32),
              ElevatedButton(
                onPressed: _salvar,
                child: Text('SALVAR',
                  style:
                    TextStyle(color: Colors.white),
                  ),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}