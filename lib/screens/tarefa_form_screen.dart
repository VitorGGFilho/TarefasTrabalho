import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/tarefa.dart';
import '../models/tipo_tarefa.dart';

class TarefaFormScreen extends StatefulWidget {
  final Tarefa? tarefa;

  TarefaFormScreen({this.tarefa});

  @override
  _TarefaFormScreenState createState() => _TarefaFormScreenState();
}

class _TarefaFormScreenState extends State<TarefaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _db = DatabaseHelper();

  late TextEditingController _descricaoController;
  late TextEditingController _dataHoraInicioController;
  late TextEditingController _dataHoraTerminoController;
  late TextEditingController _observacaoController;

  List<TipoTarefa> _tipos = [];
  int? _tipoSelecionadoId;

  DateTime? _dataInicioSelecionada;
  DateTime? _dataTerminoSelecionada;

  @override
  void initState() {
    super.initState();
    _descricaoController = TextEditingController(text: widget.tarefa?.descricao ?? '');
    _observacaoController = TextEditingController(text: widget.tarefa?.observacao ?? '');
    _tipoSelecionadoId = widget.tarefa?.tipoTarefaId;

    // Converter string para DateTime se existir
    if (widget.tarefa?.dataHoraInicio != null && widget.tarefa!.dataHoraInicio.isNotEmpty) {
      _dataInicioSelecionada = DateTime.parse(widget.tarefa!.dataHoraInicio);
      _dataHoraInicioController = TextEditingController(text: _formatarDataHora(_dataInicioSelecionada!));
    } else {
      _dataHoraInicioController = TextEditingController(text: '');
    }

    if (widget.tarefa?.dataHoraTermino != null && widget.tarefa!.dataHoraTermino.isNotEmpty) {
      _dataTerminoSelecionada = DateTime.parse(widget.tarefa!.dataHoraTermino);
      _dataHoraTerminoController = TextEditingController(text: _formatarDataHora(_dataTerminoSelecionada!));
    } else {
      _dataHoraTerminoController = TextEditingController(text: '');
    }

    _carregarTipos();
  }

  String _formatarDataHora(DateTime dataHora) {
    return '${dataHora.day.toString().padLeft(2, '0')}/${dataHora.month.toString().padLeft(2, '0')}/${dataHora.year} ${dataHora.hour.toString().padLeft(2, '0')}:00';
  }

  String _formatarParaSalvar(DateTime dataHora) {
    return '${dataHora.year}-${dataHora.month.toString().padLeft(2, '0')}-${dataHora.day.toString().padLeft(2, '0')}T${dataHora.hour.toString().padLeft(2, '0')}:00:00';
  }

  Future<void> _carregarTipos() async {
    final tipos = await _db.getTipos();
    setState(() {
      _tipos = tipos;
    });
  }

  Future<void> _selecionarDataHoraInicio() async {
    final now = DateTime.now();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _dataInicioSelecionada ?? now,
      firstDate: now,
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(
          hour: _dataInicioSelecionada?.hour ?? now.hour,
          minute: 0,
        ),
      );
      if (pickedTime != null) {
        final dataHora = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          0,
        );
        setState(() {
          _dataInicioSelecionada = dataHora;
          _dataHoraInicioController.text = _formatarDataHora(dataHora);
        });
      }
    }
  }

  Future<void> _selecionarDataHoraTermino() async {
    final now = DateTime.now();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _dataTerminoSelecionada ?? now,
      firstDate: now,
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(
          hour: _dataTerminoSelecionada?.hour ?? now.hour,
          minute: 0,
        ),
      );
      if (pickedTime != null) {
        final dataHora = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          0,
        );
        setState(() {
          _dataTerminoSelecionada = dataHora;
          _dataHoraTerminoController.text = _formatarDataHora(dataHora);
        });
      }
    }
  }

  String? _validarDatas() {
    if (_dataInicioSelecionada != null && _dataTerminoSelecionada != null) {
      if (_dataTerminoSelecionada!.isBefore(_dataInicioSelecionada!)) {
        return 'A data/hora de término deve ser maior que a de início';
      }
      if (_dataTerminoSelecionada!.isAtSameMomentAs(_dataInicioSelecionada!)) {
        return 'A data/hora de término não pode ser igual à de início';
      }
    }
    return null;
  }

  Future<void> _salvar() async {
    // Validar se os campos estão preenchidos
    if (_descricaoController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Informe a descrição'), backgroundColor: Colors.red),
      );
      return;
    }

    if (_dataInicioSelecionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Informe a data/hora de início'), backgroundColor: Colors.red),
      );
      return;
    }

    if (_dataTerminoSelecionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Informe a data/hora de término'), backgroundColor: Colors.red),
      );
      return;
    }

    final validacao = _validarDatas();
    if (validacao != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validacao), backgroundColor: Colors.red),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      final tarefa = Tarefa(
        id: widget.tarefa?.id,
        descricao: _descricaoController.text,
        dataHoraInicio: _formatarParaSalvar(_dataInicioSelecionada!),
        dataHoraTermino: _formatarParaSalvar(_dataTerminoSelecionada!),
        observacao: _observacaoController.text,
        tipoTarefaId: _tipoSelecionadoId,
      );

      try {
        if (widget.tarefa == null) {
          await _db.insertTarefa(tarefa);
        } else {
          await _db.updateTarefa(tarefa);
        }
        Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    _dataHoraInicioController.dispose();
    _dataHoraTerminoController.dispose();
    _observacaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tarefa == null ? 'Nova Tarefa' : 'Editar Tarefa',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.deepPurple,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _descricaoController,
                decoration: InputDecoration(
                  labelText: 'Descrição',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                  labelStyle: TextStyle(color: Colors.deepPurple),
                ),
                validator: (value) =>
                value!.isEmpty ? 'Informe a descrição' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _dataHoraInicioController,
                readOnly: true,
                onTap: _selecionarDataHoraInicio,
                decoration: InputDecoration(
                  labelText: 'Data/Hora Início',
                  hintText: 'DD/MM/AAAA HH:00',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.play_arrow),
                  labelStyle: TextStyle(color: Colors.deepPurple),
                ),
                validator: (value) =>
                value!.isEmpty ? 'Informe data/hora de início' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _dataHoraTerminoController,
                readOnly: true,
                onTap: _selecionarDataHoraTermino,
                decoration: InputDecoration(
                  labelText: 'Data/Hora Término',
                  hintText: 'DD/MM/AAAA HH:00',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.stop),
                  labelStyle: TextStyle(color: Colors.deepPurple),
                ),
                validator: (value) =>
                value!.isEmpty ? 'Informe data/hora de término' : null,
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<int>(
                decoration: InputDecoration(
                  labelText: 'Tipo de Tarefa',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                  labelStyle: TextStyle(color: Colors.deepPurple),
                ),
                value: _tipoSelecionadoId,
                items: [
                  DropdownMenuItem(value: null, child: Text('Sem tipo')),
                  ..._tipos.map((tipo) => DropdownMenuItem(
                    value: tipo.id,
                    child: Text(tipo.nome),
                  )),
                ],
                onChanged: (value) {
                  setState(() {
                    _tipoSelecionadoId = value;
                  });
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _observacaoController,
                decoration: InputDecoration(
                  labelText: 'Observação',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                  labelStyle: TextStyle(color: Colors.deepPurple),
                ),
                maxLines: 3,
              ),
              SizedBox(height: 32),
              ElevatedButton(
                onPressed: _salvar,
                child: Text('SALVAR',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}