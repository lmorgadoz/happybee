import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../models/brushing_session_model.dart';
import '../models/child_model.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';

class BrushingSessionScreen extends StatefulWidget {
  final ChildModel child;

  const BrushingSessionScreen({super.key, required this.child});

  @override
  State<BrushingSessionScreen> createState() => _BrushingSessionScreenState();
}

class _BrushingSessionScreenState extends State<BrushingSessionScreen> {
  // DURACIÓN CONFIGURABLE (120 segundos = 2 minutos)
  static const int totalDurationSeconds = 120;

  final _firestoreService = FirestoreService();
  Timer? _timer;
  int _elapsedSeconds = 0;
  late int _randomCameraTriggerSecond;

  bool _cameraTriggered = false;
  bool _showCameraOverlay = false;
  bool _isCapturingPhoto = false;
  bool _isSavingSession = false;

  CameraController? _cameraController;
  String? _evidenciaBase64;
  String _estadoEvidencia = 'sin_evidencia';

  @override
  void initState() {
    super.initState();
    // Momento aleatorio durante la sesión activa (entre el segundo 15 y 90)
    _randomCameraTriggerSecond = Random().nextInt(75) + 15;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_showCameraOverlay || _isSavingSession) return;

      setState(() {
        _elapsedSeconds++;
      });

      if (_elapsedSeconds == _randomCameraTriggerSecond && !_cameraTriggered) {
        _cameraTriggered = true;
        _triggerRandomCameraVerification();
      }

      if (_elapsedSeconds >= totalDurationSeconds) {
        _finishSession();
      }
    });
  }

  Future<void> _triggerRandomCameraVerification() async {
    if (!mounted) return;

    // Informar al usuario antes de pedir permiso y abrir cámara
    final autorizado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Verificación de Cepillado'),
        content: const Text(
          '¡Momento aleatorio de control! Se solicitará acceso a la cámara real del dispositivo para tomar una fotografía de evidencia.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Omitir'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );

    if (autorizado != true) {
      _handleCameraUnavailable('Verificación omitida. La sesión continúa sin evidencia.');
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _handleCameraUnavailable('No se detectó cámara disponible en el dispositivo.');
        return;
      }

      // Usar cámara frontal si existe, si no la principal
      final selectedCam = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        selectedCam,
        ResolutionPreset.low,
        enableAudio: false,
      );

      // Solicita el permiso nativo de cámara al sistema operativo Android
      await _cameraController!.initialize();
      if (!mounted) return;
      setState(() => _showCameraOverlay = true);
    } on CameraException catch (e) {
      if (e.code.contains('AccessDenied')) {
        _handleCameraUnavailable(
          'Permiso de cámara denegado. La sesión continuará y se guardará sin evidencia.',
        );
      } else {
        _handleCameraUnavailable(
          'Error de cámara (${e.code}). La sesión continúa sin evidencia.',
        );
      }
    } catch (e) {
      _handleCameraUnavailable('Error al iniciar la cámara. La sesión continúa sin evidencia.');
    }
  }

  void _handleCameraUnavailable(String message) {
    if (!mounted) return;
    setState(() {
      _estadoEvidencia = 'sin_evidencia';
      _evidenciaBase64 = null;
      _showCameraOverlay = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange.shade800,
      ),
    );
  }

  Future<void> _captureRealPhoto() async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized ||
        _isCapturingPhoto) {
      return;
    }

    setState(() => _isCapturingPhoto = true);

    try {
      final xFile = await _cameraController!.takePicture();
      final bytes = await xFile.readAsBytes();
      final base64Str = base64Encode(bytes);

      await _cameraController?.dispose();
      _cameraController = null;

      if (!mounted) return;
      setState(() {
        _evidenciaBase64 = 'data:image/jpeg;base64,$base64Str';
        _estadoEvidencia = 'con_evidencia';
        _showCameraOverlay = false;
        _isCapturingPhoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Evidencia fotográfica capturada! Continúa cepillando.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _isCapturingPhoto = false;
      await _cameraController?.dispose();
      _cameraController = null;
      _handleCameraUnavailable('Fallo al capturar foto. La sesión continúa sin evidencia.');
    }
  }

  Future<void> _finishSession() async {
    // Bloqueo anti-duplicados
    if (_isSavingSession) return;
    setState(() => _isSavingSession = true);
    _timer?.cancel();

    try {
      final session = BrushingSessionModel(
        id: '',
        childId: widget.child.id,
        apoderadoUid: widget.child.apoderadoUid,
        fecha: DateTime.now(),
        duracion: _elapsedSeconds > 0 ? _elapsedSeconds : 1,
        estado: 'completada',
        evidenciaUrl: _evidenciaBase64,
        estadoEvidencia: _estadoEvidencia,
      );

      await _firestoreService.saveBrushingSession(session);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Sesión de cepillado guardada en Firebase!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSavingSession = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar sesión: $e')),
      );
    }
  }

  Map<String, String> _getCurrentZoneGuide() {
    final quarter = totalDurationSeconds ~/ 4;
    if (_elapsedSeconds < quarter) {
      return {
        'zona': 'Zona 1: Muelas Superiores',
        'tecnica': 'Realiza movimientos circulares y de barrido suave desde la encía hacia abajo.',
      };
    } else if (_elapsedSeconds < quarter * 2) {
      return {
        'zona': 'Zona 2: Muelas Inferiores',
        'tecnica': 'Cepilla las superficies de masticación y realiza barrido desde la encía hacia arriba.',
      };
    } else if (_elapsedSeconds < quarter * 3) {
      return {
        'zona': 'Zona 3: Dientes Frontales',
        'tecnica': 'Inclina el cepillo 45° y barre verticalmente de encía a diente por fuera y por dentro.',
      };
    } else {
      return {
        'zona': 'Zona 4: Encías y Lengua',
        'tecnica': 'Finaliza con un barrido suave sobre la lengua de atrás hacia adelante.',
      };
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = (totalDurationSeconds - _elapsedSeconds).clamp(0, totalDurationSeconds);
    final minutes = (remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (remaining % 60).toString().padLeft(2, '0');
    final progress = (_elapsedSeconds / totalDurationSeconds).clamp(0.0, 1.0);
    final guide = _getCurrentZoneGuide();

    return Scaffold(
      appBar: AppBar(
        title: Text('Cepillado de ${widget.child.nombre}'),
      ),
      body: _showCameraOverlay && _cameraController != null
          ? Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  color: AppTheme.amarilloHappyBee,
                  child: const Text(
                    '¡Sonríe con tu cepillo! Toma la foto real de evidencia',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppTheme.negroTexto,
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1 / _cameraController!.value.aspectRatio,
                      child: CameraPreview(_cameraController!),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isCapturingPhoto ? null : _captureRealPhoto,
                      icon: const Icon(Icons.camera_alt),
                      label: Text(
                        _isCapturingPhoto ? 'Guardando foto...' : 'Capturar Fotografía',
                      ),
                    ),
                  ),
                ),
              ],
            )
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Image.asset(
                        'assets/brand/logo/2021- Round Logo 02.png',
                        height: 90,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '$minutes:$seconds',
                        style: const TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.azulPrincipal,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        borderRadius: BorderRadius.circular(10),
                        backgroundColor: AppTheme.celesteClaro,
                        color: AppTheme.amarilloAbeja,
                      ),
                    ],
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.azulMedio, width: 2),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.clean_hands,
                          size: 44,
                          color: AppTheme.azulPrincipal,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          guide['zona']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.azulPrincipal,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          guide['tecnica']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppTheme.negroTexto,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Chip(
                        backgroundColor: _estadoEvidencia == 'con_evidencia'
                            ? Colors.green.shade100
                            : AppTheme.cremaSuave,
                        label: Text(
                          _estadoEvidencia == 'con_evidencia'
                              ? 'Evidencia fotográfica lista'
                              : 'Evidencia aleatoria pendiente',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSavingSession ? null : _finishSession,
                          child: _isSavingSession
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('Finalizar y Guardar Sesión'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}