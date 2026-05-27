class Tarefa {
  int? id;
  String descricao;
  String dataHoraInicio;
  String dataHoraTermino;
  String observacao;
  int? tipoTarefaId;

  Tarefa({
    this.id,
    required this.descricao,
    required this.dataHoraInicio,
    required this.dataHoraTermino,
    required this.observacao,
    this.tipoTarefaId,
  });

  // Converter para Map (SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'descricao': descricao,
      'dataHoraInicio': dataHoraInicio,
      'dataHoraTermino': dataHoraTermino,
      'observacao': observacao,
      'tipoTarefaId': tipoTarefaId,
    };
  }

  factory Tarefa.fromMap(Map<String, dynamic> map) {
    return Tarefa(
      id: map['id'],
      descricao: map['descricao'],
      dataHoraInicio: map['dataHoraInicio'],
      dataHoraTermino: map['dataHoraTermino'],
      observacao: map['observacao'],
      tipoTarefaId: map['tipoTarefaId'],
    );
  }
}