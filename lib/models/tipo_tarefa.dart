class TipoTarefa {
  int? id;
  String nome;

  TipoTarefa({this.id, required this.nome});

  // Converter para Map (SQLite)
  Map<String, dynamic> toMap() {
    return {'id': id, 'nome': nome};
  }

  factory TipoTarefa.fromMap(Map<String, dynamic> map) {
    return TipoTarefa(
      id: map['id'],
      nome: map['nome'],
    );
  }
}