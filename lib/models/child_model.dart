class ChildModel {
  final String id;
  final String apoderadoUid;
  final String nombre;
  final int edad;
  final String avatar;

  ChildModel({
    required this.id,
    required this.apoderadoUid,
    required this.nombre,
    required this.edad,
    required this.avatar,
  });

  Map<String, dynamic> toMap() {
    return {
      'apoderadoUid': apoderadoUid,
      'nombre': nombre,
      'edad': edad,
      'avatar': avatar,
    };
  }

  factory ChildModel.fromMap(String id, Map<String, dynamic> map) {
    return ChildModel(
      id: id,
      apoderadoUid: map['apoderadoUid'] ?? '',
      nombre: map['nombre'] ?? '',
      edad: (map['edad'] ?? 7) as int,
      avatar: map['avatar'] ?? 'abeja_1',
    );
  }
}