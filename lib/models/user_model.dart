class UserModel {
  final String uid;
  final String nombre;
  final String email;
  final String rol;

  UserModel({
    required this.uid,
    required this.nombre,
    required this.email,
    this.rol = 'apoderado',
  });

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'email': email,
      'rol': rol,
    };
  }

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    return UserModel(
      uid: uid,
      nombre: map['nombre'] ?? '',
      email: map['email'] ?? '',
      rol: map['rol'] ?? 'apoderado',
    );
  }
}