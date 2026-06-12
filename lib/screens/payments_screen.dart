import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_constructora/theme/app_theme.dart';
import 'package:app_constructora/providers/user_provider.dart';

class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();

    if (userProvider.pendingReservation) {
      // ESCENARIO 2: Reserva Pendiente
      return Scaffold(
        appBar: AppBar(title: const Text('Completar Reserva')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.request_quote_rounded, size: 80, color: Colors.orange),
              const SizedBox(height: 16),
              Text('Reserva Pendiente', style: Theme.of(context).textTheme.displayMedium, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text('Para congelar el precio y dar inicio a tu proyecto, por favor realiza el pago de la reserva oficial.', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
              const SizedBox(height: 32),
              
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.orange.shade200)),
                child: Column(
                  children: [
                    const Text('Total del Presupuesto', style: TextStyle(color: Colors.grey)),
                    Text('\$${userProvider.budgetTotal.toStringAsFixed(2)} USD', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const Divider(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Monto de Reserva (5%)', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('\$${(userProvider.budgetTotal * 0.05).toStringAsFixed(2)} USD', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.orange)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              ElevatedButton(
                onPressed: () {
                  // Simular pago y pasar a tener proyecto activo
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pago procesado con éxito. ¡Bienvenido!')));
                  context.read<UserProvider>().payReservation();
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 20)),
                child: const Text('Pagar Reserva Ahora', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      );
    }

    if (userProvider.hasActiveProject) {
      // ESCENARIO 3: Usuario con Proyecto Activo (Recibo detallado + ListView de Cuotas)
      return Scaffold(
        appBar: AppBar(title: const Text('Tus Pagos')),
        body: Column(
          children: [
            // Panel Superior: Recibo Detallado de Estudios Iniciales
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(color: Colors.white, borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Row(
                    children: [
                      Icon(Icons.receipt_long, color: AppTheme.primaryColor),
                      SizedBox(width: 8),
                      Text('Desglose Inicial: Estudios de Construcción', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildReceiptRow('Topografía del terreno', '\$800.00'),
                  _buildReceiptRow('Estudio de Mecánica de Suelos', '\$1,200.00'),
                  _buildReceiptRow('Planos Arquitectónicos Base', '\$500.00'),
                  const Divider(height: 24),
                  _buildReceiptRow('Total Fijo Cubierto', '\$2,500.00', isBold: true),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Panel Inferior: Cronograma de Cuotas (ListView)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(padding: EdgeInsets.symmetric(vertical: 8.0), child: Text('Cronograma de Ejecución', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                    Expanded(
                      child: ListView(
                        children: [
                           // Pasado (Verde)
                           _buildPaymentTile(title: 'Pago de Reserva Oficial', date: '01 Jun, 2026', amount: '\$${(userProvider.budgetTotal * 0.05).toStringAsFixed(2)}', status: 'Pagado', isPast: true),
                           // Actual Pendiente (Naranja/Destacado)
                           _buildPaymentTile(title: 'Cuota 1: Cimientos', date: 'Vence: 15 Jul, 2026', amount: '\$${(userProvider.budgetTotal * 0.10).toStringAsFixed(2)}', status: 'Pendiente', isCurrent: true),
                           // Futuros (Gris/Bloqueado)
                           _buildPaymentTile(title: 'Cuota 2: Mampostería', date: 'Estimado: Sep, 2026', amount: '\$${(userProvider.budgetTotal * 0.15).toStringAsFixed(2)}', status: 'Próximamente', isLocked: true),
                           _buildPaymentTile(title: 'Cuota 3: Techado', date: 'Estimado: Nov, 2026', amount: '\$${(userProvider.budgetTotal * 0.15).toStringAsFixed(2)}', status: 'Próximamente', isLocked: true),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // ESCENARIO 1: Estado Totalmente Vacío (Sin proyecto ni reserva)
    return Scaffold(
      appBar: AppBar(title: const Text('Pagos')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.account_balance_wallet_outlined, size: 80, color: Colors.grey),
              const SizedBox(height: 24),
              Text('No hay pagos pendientes.', style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text('Cuando tengas un presupuesto aceptado, verás aquí tu cronograma y cuotas.', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String concept, String amount, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(concept, style: TextStyle(color: isBold ? Colors.black : Colors.grey.shade700, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(amount, style: TextStyle(color: isBold ? Colors.black : Colors.grey.shade700, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _buildPaymentTile({required String title, required String date, required String amount, required String status, bool isPast = false, bool isCurrent = false, bool isLocked = false}) {
    Color cardColor = Colors.white;
    Color iconColor = Colors.grey;
    IconData iconData = Icons.lock_outline;
    
    if (isPast) {
      iconColor = Colors.green;
      iconData = Icons.check_circle;
    } else if (isCurrent) {
      cardColor = Colors.orange.shade50;
      iconColor = Colors.orange;
      iconData = Icons.access_time_filled;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor, 
        borderRadius: BorderRadius.circular(16), 
        border: isCurrent ? Border.all(color: Colors.orange.shade200) : null,
        boxShadow: [if (!isLocked) BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 5, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: iconColor.withOpacity(0.1), shape: BoxShape.circle), child: Icon(iconData, color: iconColor)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isLocked ? Colors.grey : Colors.black)),
                const SizedBox(height: 4),
                Text(date, style: TextStyle(color: isLocked ? Colors.grey.shade400 : AppTheme.textSecondaryColor, fontSize: 13)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(amount, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isLocked ? Colors.grey : Colors.black)),
              const SizedBox(height: 4),
              isCurrent 
                ? ElevatedButton(onPressed: (){}, style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, minimumSize: const Size(60, 30), padding: const EdgeInsets.symmetric(horizontal: 12)), child: const Text('Pagar', style: TextStyle(fontSize: 12)))
                : Text(status, style: TextStyle(color: isPast ? Colors.green : Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
