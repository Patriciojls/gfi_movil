class MetaModel {
  final int? id;
  final String titulo;
  final double actual;
  final double total;
  final String fecha;

  MetaModel ({this.id,
  required this.titulo,
  required this.actual,
  required this.total,
  required this.fecha,
});

  factory MetaModel.fromJson(Map<String, dynamic> json){
    return MetaModel(
      id: json['id'] != null ? int.parse(json['id'].toString()) : null,
      titulo: json['titulo'].toString(),
      actual: double.parse(json['actual'].toString()),
      total: double.parse(json['total'].toString()),
      fecha: json['fecha'].toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'titulo': titulo,
      'actual': actual,
      'total': total,
      'fecha': fecha,
    };
  }

}