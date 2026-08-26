class Abastecimento {
  String id;
  String data;
  String combustivel;
  double litros;
  double valorPago;
  double quilometragem;

  Abastecimento({
    required this.id,
    required this.data,
    required this.combustivel,
    required this.litros,
    required this.valorPago,
    required this.quilometragem,
  });

  double get precoPorLitro => litros > 0 ? valorPago / litros : 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'data': data,
      'combustivel': combustivel,
      'litros': litros,
      'valorPago': valorPago,
      'quilometragem': quilometragem,
    };
  }

  factory Abastecimento.fromMap(Map<String, dynamic> map) {
    return Abastecimento(
      id: map['id'],
      data: map['data'],
      combustivel: map['combustivel'],
      litros: (map['litros'] as num).toDouble(),
      valorPago: (map['valorPago'] as num).toDouble(),
      quilometragem: (map['quilometragem'] as num).toDouble(),
    );
  }
}