import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/brushing_session_model.dart';
import '../models/child_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import 'brushing_session_screen.dart';
import 'child_form_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  String? _selectedChildId;

  Widget _buildEvidenceThumbnail(String? dataUri) {
    if (dataUri == null || !dataUri.contains(',')) {
      return const CircleAvatar(
        backgroundColor: AppTheme.celesteClaro,
        child: Icon(Icons.no_photography, color: AppTheme.azulPrincipal),
      );
    }
    try {
      final bytes = base64Decode(dataUri.split(',').last);
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          bytes,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
        ),
      );
    } catch (_) {
      return const Icon(Icons.broken_image);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/brand/logo/Happy Bee Logo_White Transparent (1).png',
              height: 32,
            ),
            const SizedBox(width: 8),
            const Text('Panel Apoderado'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => _authService.logout(),
          ),
        ],
      ),
      body: StreamBuilder<List<ChildModel>>(
        stream: _firestoreService.getChildrenStream(user.uid),
        builder: (context, childSnap) {
          if (childSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final children = childSnap.data ?? [];
          ChildModel? activeChild;
          if (children.isNotEmpty) {
            activeChild = children.firstWhere(
              (c) => c.id == _selectedChildId,
              orElse: () => children.first,
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // SECCIÓN PERFIL INFANTIL (RF-03)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Perfiles Infantiles',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.azulPrincipal,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChildFormScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.add_circle),
                      label: const Text('Agregar'),
                    ),
                  ],
                ),
                if (children.isEmpty)
                  Card(
                    color: AppTheme.cremaSuave,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text(
                            'Aún no has creado un perfil infantil (7 a 12 años).',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ChildFormScreen(),
                              ),
                            ),
                            child: const Text('Crear Perfil Infantil'),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  SizedBox(
                    height: 92,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: children.length,
                      itemBuilder: (context, index) {
                        final child = children[index];
                        final isSelected = child.id == activeChild?.id;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedChildId = child.id),
                          child: Container(
                            width: 190,
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.amarilloHappyBee
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.azulPrincipal,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Image.asset(
                                  'assets/brand/logo/2021- Round Logo 02.png',
                                  height: 44,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        child.nombre,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text('${child.edad} años'),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 18),
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ChildFormScreen(existingChild: child),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.amarilloAbeja,
                      foregroundColor: AppTheme.negroTexto,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            BrushingSessionScreen(child: activeChild!),
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 28),
                    label: Text(
                      'Iniciar Cepillado para ${activeChild!.nombre} (2 min)',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                // SECCIÓN HISTORIAL Y SEGUIMIENTO (RF-26)
                const Text(
                  'Historial de Sesiones',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.azulPrincipal,
                  ),
                ),
                const SizedBox(height: 8),
                StreamBuilder<List<BrushingSessionModel>>(
                  stream: _firestoreService.getSessionsStream(user.uid),
                  builder: (context, sessionSnap) {
                    if (sessionSnap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final sessions = sessionSnap.data ?? [];
                    final conEvidencia = sessions
                        .where((s) => s.estadoEvidencia == 'con_evidencia')
                        .length;

                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                title: 'Total Sesiones',
                                value: '${sessions.length}',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                title: 'Con Evidencia',
                                value: '$conEvidencia',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (sessions.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              'No hay sesiones registradas todavía.',
                              textAlign: TextAlign.center,
                            ),
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: sessions.length,
                            itemBuilder: (context, idx) {
                              final s = sessions[idx];
                              final dateStr =
                                  DateFormat('dd/MM/yyyy HH:mm').format(s.fecha);
                              final hasPhoto =
                                  s.estadoEvidencia == 'con_evidencia';

                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  leading: _buildEvidenceThumbnail(s.evidenciaUrl),
                                  title: Text(
                                    'Duración: ${s.duracion} seg • ${s.estado}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '$dateStr\n${hasPhoto ? "Con evidencia fotográfica" : "Sin evidencia"}',
                                  ),
                                  isThreeLine: true,
                                ),
                              );
                            },
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;

  const _StatCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.celesteClaro),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.azulPrincipal,
            ),
          ),
          Text(title, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}