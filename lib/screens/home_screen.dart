import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_constructora/theme/app_theme.dart';
import 'package:app_constructora/providers/user_provider.dart';
import 'package:app_constructora/screens/main_screen.dart';
import 'package:app_constructora/screens/voice_prompt_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();

    if (!userProvider.hasActiveProject) {
      // Estado vacío para nuevo usuario
      return Scaffold(
        appBar: AppBar(title: const Text('Inicio')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.home_work_outlined, size: 100, color: AppTheme.primaryColor),
                const SizedBox(height: 32),
                Text('Construye la casa de tus sueños', style: Theme.of(context).textTheme.displayMedium, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                Text('Comienza tu proyecto cotizando de forma gratuita.', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const VoicePromptScreen(),
                        ),
                      );
                    },
                    child: const Text('Solicitar Presupuesto'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Estado poblado (Usuario ficticio)
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio'),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none_rounded), onPressed: () {}),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hola, ${userProvider.userName.split(' ')[0]} 👋', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 8),
            Text('Aquí tienes el resumen de tu proyecto', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 32),

            _buildStatusCard(context, userProvider.globalProgress),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _buildInfoCard(context, title: 'Próxima cuota a pagar', value: '15 de Oct', subValue: '\$15,000 USD', icon: Icons.calendar_month_rounded, color: Colors.orange, onTap: () {
                  context.findAncestorStateOfType<MainScreenState>()?.onItemTapped(3); // Pestaña Pagos
                })),
                const SizedBox(width: 16),
                Expanded(child: _buildInfoCard(context, title: 'Días Restantes', value: '142', subValue: 'Para entrega', icon: Icons.timer_outlined, color: Colors.green, onTap: () {
                  context.findAncestorStateOfType<MainScreenState>()?.onItemTapped(2); // Pestaña Proyecto
                })),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, double progress) {
    return GestureDetector(
      onTap: () {
        context.findAncestorStateOfType<MainScreenState>()?.onItemTapped(2); // Pestaña "Mi Obra"
      },
      child: Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(color: AppTheme.primaryColor, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Estado de obra general', style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w500)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                  child: const Text('En curso', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('${progress.toInt()}%', style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: progress / 100, backgroundColor: Colors.white30, valueColor: const AlwaysStoppedAnimation<Color>(Colors.white), minHeight: 8)),
            const SizedBox(height: 16),
            const Text('Toca aquí para ver los detalles', style: TextStyle(color: Colors.white70, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, {required String title, required String value, required String subValue, required IconData icon, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 24)),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(subValue, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.primaryColor)),
          ],
        ),
      ),
    );
  }
}
