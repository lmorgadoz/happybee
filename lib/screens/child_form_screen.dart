import 'package:flutter/material.dart';
import '../models/child_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';

class ChildFormScreen extends StatefulWidget {
  final ChildModel? existingChild;

  const ChildFormScreen({super.key, this.existingChild});

  @override
  State<ChildFormScreen> createState() => _ChildFormScreenState();
}

class _ChildFormScreenState extends State<ChildFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();
  final _authService = AuthService();

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _edadCtrl;
  String _selectedAvatar = 'abeja_amarilla';
  bool _saving = false;

  static const _avatars = [
    _AvatarOption('abeja_amarilla', 'Abeja Sol', AppTheme.amarilloAbeja),
    _AvatarOption('abeja_azul', 'Abeja Cielo', AppTheme.azulMedio),
    _AvatarOption('abeja_celeste', 'Abeja Nube', AppTheme.celesteClaro),
  ];

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.existingChild?.nombre ?? '');
    _edadCtrl = TextEditingController(
      text: widget.existingChild != null ? widget.existingChild!.edad.toString() : '',
    );
    if (widget.existingChild != null) {
      _selectedAvatar = widget.existingChild!.avatar;
    }
  }

  Future<void> _saveChild() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    try {
      final uid = _authService.currentUser!.uid;
      final child = ChildModel(
        id: widget.existingChild?.id ?? '',
        apoderadoUid: uid,
        nombre: _nombreCtrl.text.trim(),
        edad: int.parse(_edadCtrl.text.trim()),
        avatar: _selectedAvatar,
      );

      if (widget.existingChild == null) {
        await _firestoreService.createChild(child);
      } else {
        await _firestoreService.updateChild(child);
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar perfil: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _edadCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingChild != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Perfil Infantil' : 'Nuevo Perfil Infantil'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.cremaSuave,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.amarilloAbeja),
                ),
                child: const Text(
                  'Usa un nombre o apodo ficticio para el perfil infantil (7 a 12 años).',
                  style: TextStyle(fontSize: 13, color: AppTheme.negroTexto),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre o apodo del niño/a',
                  prefixIcon: Icon(Icons.child_care),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Ingresa un nombre' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _edadCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Edad (7 a 12 años)',
                  prefixIcon: Icon(Icons.cake),
                ),
                validator: (v) {
                  final edad = int.tryParse(v ?? '');
                  if (edad == null || edad < 7 || edad > 12) {
                    return 'La edad debe estar entre 7 y 12 años';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Selecciona un avatar:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppTheme.azulPrincipal,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _avatars.map((av) {
                  final selected = _selectedAvatar == av.id;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedAvatar = av.id),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: av.color,
                            border: Border.all(
                              color: selected
                                  ? AppTheme.azulPrincipal
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: Image.asset(
                            'assets/brand/logo/2021- Round Logo 02.png',
                            height: 56,
                            width: 56,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          av.label,
                          style: TextStyle(
                            fontWeight:
                                selected ? FontWeight.bold : FontWeight.normal,
                            color: AppTheme.negroTexto,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _saving ? null : _saveChild,
                child: _saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(isEditing ? 'Actualizar Perfil' : 'Guardar Perfil'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarOption {
  final String id;
  final String label;
  final Color color;

  const _AvatarOption(this.id, this.label, this.color);
}