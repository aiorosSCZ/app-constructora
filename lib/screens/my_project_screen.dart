import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_constructora/theme/app_theme.dart';
import 'package:app_constructora/providers/user_provider.dart';

class MyProjectScreen extends StatefulWidget {
  const MyProjectScreen({super.key});

  @override
  State<MyProjectScreen> createState() => _MyProjectScreenState();
}

class _MyProjectScreenState extends State<MyProjectScreen> {
  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final double _progress = userProvider.globalProgress;

    if (!userProvider.hasActiveProject) {
      // Estado vacío
      return Scaffold(
        appBar: AppBar(title: const Text('Mi Obra')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.maps_home_work_outlined, size: 80, color: Colors.grey),
                const SizedBox(height: 24),
                Text('Aún no tienes una obra en curso.', style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text('Solicita tu presupuesto para comenzar.', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      );
    }

    // Estado con proyecto activo
    return Scaffold(
      appBar: AppBar(title: const Text('Mi Obra')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // CONTROL OCULTO (DEBUG) ----
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text('Panel de Debug: Progreso de la obra', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  Slider(
                    value: _progress,
                    min: 0, max: 100, divisions: 100,
                    activeColor: Colors.red,
                    label: '${_progress.toInt()}%',
                    onChanged: (val) {
                      context.read<UserProvider>().setProgress(val);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // ---------------------------

            Text('Recursos en Sitio', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            _buildManagerCard(context),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildResourceStat(Icons.engineering, '12', 'Obreros activos')),
                const SizedBox(width: 12),
                Expanded(child: _buildResourceStat(Icons.fire_truck_outlined, '4', 'Maquinaria')),
              ],
            ),
            
            const SizedBox(height: 32),
            Text('Documentos del Proyecto', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDocCard(context, Icons.picture_as_pdf, 'Planos Arquitectónicos', 'Ver PDF'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDocCard(context, Icons.view_in_ar, 'Boceto 3D y Renders', 'Ver Galería'),
                ),
              ],
            ),

            const SizedBox(height: 32),
            Text('Línea de Tiempo', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            
            // Fases dependientes de _progress
            // Fase 1: Cimientos (0 - 33)
            _buildDynamicTimelineNode(
              context, 
              _progress,
              title: 'Cimientos y Estructura Base', 
              startThreshold: 0, 
              endThreshold: 33, 
              isLast: false
            ),
            
            // Fase 2: Obra Gruesa (34 - 66)
            _buildDynamicTimelineNode(
              context, 
              _progress,
              title: 'Mampostería y Obra Gruesa', 
              startThreshold: 34, 
              endThreshold: 66, 
              isLast: false
            ),
            
            // Fase 3: Acabados (67 - 100)
            _buildDynamicTimelineNode(
              context, 
              _progress,
              title: 'Acabados, Pintura y Entrega', 
              startThreshold: 67, 
              endThreshold: 100, 
              isLast: true
            ),

            const SizedBox(height: 32),
            Text('Galería de Avances', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            _buildGallery(_progress),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildResourceStat(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 2))]),
      child: Column(
        children: [
          Icon(icon, color: Colors.blueGrey, size: 28),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildDocCard(BuildContext context, IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.blueGrey.shade100)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: AppTheme.primaryColor)),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: AppTheme.primaryColor, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildManagerCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Row(
        children: [
          const CircleAvatar(radius: 30, backgroundColor: AppTheme.backgroundColor, child: Icon(Icons.person, size: 30, color: AppTheme.secondaryColor)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ing. Roberto Gómez', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const Text('Director de Proyecto', style: TextStyle(color: AppTheme.textSecondaryColor)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.chat_bubble_outline, color: AppTheme.primaryColor), onPressed: () {})
        ],
      ),
    );
  }

  Widget _buildDynamicTimelineNode(BuildContext context, double _progress, {required String title, required int startThreshold, required int endThreshold, required bool isLast}) {
    bool isPast = _progress > endThreshold;
    bool isCurrent = _progress >= startThreshold && _progress <= endThreshold;
    
    // Si la progresión es menor a 0 en casos raros
    if (_progress == 100 && startThreshold == 67) {
       isPast = true;
       isCurrent = false; // El último se marca completado si estamos a 100%
    }

    String dateStr = 'Pendiente';
    if (isPast) dateStr = 'Completado';
    if (isCurrent) dateStr = 'En curso (${_progress.toInt()}%)';
    if (_progress == 100 && startThreshold >= 67) dateStr = 'Proyecto Finalizado';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 20, height: 20, 
              decoration: BoxDecoration(
                shape: BoxShape.circle, 
                color: isPast ? AppTheme.primaryColor : (isCurrent ? Colors.orange : Colors.grey.shade300), 
                border: isCurrent ? Border.all(color: Colors.orange.shade200, width: 4) : null
              )
            ),
            if (!isLast) Container(width: 2, height: 50, color: isPast ? AppTheme.primaryColor : Colors.grey.shade300),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Text(title, style: TextStyle(fontSize: 16, fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500, color: isCurrent ? Colors.black87 : (isPast ? Colors.black87 : Colors.grey))),
               const SizedBox(height: 4),
               Text(dateStr, style: TextStyle(fontSize: 13, color: isCurrent ? Colors.orange.shade800 : AppTheme.textSecondaryColor)),
               const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGallery(double _progress) {
    // Definimos cuántas fotos hay basadas en la fase
    int photosCount = 2; // Cimientos
    if (_progress > 33) photosCount = 4; // Obra Gruesa
    if (_progress > 66) photosCount = 6; // Acabados

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.2),
      itemCount: photosCount,
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            color: Colors.grey.shade300,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Icon(Icons.construction, size: 40, color: Colors.grey.shade500),
                Positioned(bottom: 0, left: 0, right: 0, child: Container(padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8), color: Colors.black54, child: Text('Avance ${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 12)))),
              ],
            ),
          ),
        );
      },
    );
  }
}
