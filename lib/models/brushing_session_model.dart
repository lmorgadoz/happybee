import 'package:cloud_firestore/cloud_firestore.dart';

class BrushingSessionModel {
  final String id;
  final String childId;
  final String apoderadoUid;
  final DateTime fecha;
  final int duracion;
  final String estado;
  final String? evidenciaUrl;
  final String estadoEvidencia;

  BrushingSessionModel({
    required this.id,
    required this.childId,
    required this.apoderadoUid,
    required this.fecha,
    required this.duracion,
    required this.estado,
    this.evidenciaUrl,
    required this.estadoEvidencia,
  });

  Map<String, dynamic> toMap() {
    return {
      'childId': childId,
      'apoderadoUid': apoderadoUid,
      'fecha': Timestamp.fromDate(fecha),
      'duracion': duracion,
      'estado': estado,
      'evidenciaUrl': evidenciaUrl,
      'estadoEvidencia': estadoEvidencia,
    };
  }

  factory BrushingSessionModel.fromMap(String id, Map<String, dynamic> map) {
    final rawDate = map['fecha'];
    DateTime parsedDate = DateTime.now();
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    }
    return BrushingSessionModel(
      id: id,
      childId: map['childId'] ?? '',
      apoderadoUid: map['apoderadoUid'] ?? '',
      fecha: parsedDate,
      duracion: (map['duracion'] ?? 0) as int,
      estado: map['estado'] ?? 'completada',
      evidenciaUrl: map['evidenciaUrl'] as String?,
      estadoEvidencia: map['estadoEvidencia'] ?? 'sin_evidencia',
    );
  }
}