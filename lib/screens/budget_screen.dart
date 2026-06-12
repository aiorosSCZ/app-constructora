import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_constructora/theme/app_theme.dart';
import 'package:app_constructora/providers/user_provider.dart';
import 'package:app_constructora/screens/main_screen.dart';
import 'package:app_constructora/services/ia_service.dart';

class BudgetScreen extends StatefulWidget {
  final IaCotizacionResult? initialData;
  const BudgetScreen({super.key, this.initialData});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  // Variables del formulario interactivo
  final _addressController = TextEditingController();
  final _m2TerrenoController = TextEditingController();
  final _m2ConstruirController = TextEditingController();
  final _adicionalesController = TextEditingController();

  final List<String> _ambientes = ['Living', 'Comedor', 'Sala de estar', 'Estacionamiento', 'Cocina', 'Lavandería', 'Balcón/Terraza', 'Jardín'];
  final List<String> _ambientesSeleccionados = [];

  int _habitaciones = 1;
  int _banos = 1;
  
  String _materialSeleccionado = 'Estándar'; // Estándar, Premium, Lujo

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      final data = widget.initialData!;
      _addressController.text = data.ubicacion;
      if (data.m2Terreno > 0) _m2TerrenoController.text = data.m2Terreno.toString();
      if (data.m2Construir > 0) _m2ConstruirController.text = data.m2Construir.toString();
      _habitaciones = data.habitaciones;
      _banos = data.banos;
      if (['Estándar', 'Premium', 'Lujo'].contains(data.calidadMateriales)) {
        _materialSeleccionado = data.calidadMateriales;
      }
      for (var amb in data.ambientes) {
        if (_ambientes.contains(amb) && !_ambientesSeleccionados.contains(amb)) {
          _ambientesSeleccionados.add(amb);
        }
      }
      _adicionalesController.text = data.adicionales;
    }
  }

  String _getMaterialDescription(String material) {
    switch (material) {
      case 'Premium':
        return 'Pisos de porcelanato 90x90, grifería monocomando de diseño, aislamiento térmico avanzado, losa radiante, ventanas DVH herméticas y mesadas de cuarzo o granito.';
      case 'Lujo':
        return 'Mármoles importados, carpintería de PVC línea europea (triple vidrio), sistemas de hogar inteligente integrados, pisos de madera noble y climatización zonificada de alta gama.';
      case 'Estándar':
      default:
        return 'Construcción en ladrillo estructural, cerámicas esmaltadas 60x60, grifería tradicional de cierre cuerito y aberturas clásicas de aluminio natural.';
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _m2TerrenoController.dispose();
    _m2ConstruirController.dispose();
    _adicionalesController.dispose();
    super.dispose();
  }

  void _calcularMostrarModal() {
    FocusScope.of(context).unfocus(); // Cerrar teclado
    
    final int m2Construir = int.tryParse(_m2ConstruirController.text) ?? 0;
    
    if (m2Construir <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor, ingresa los M2 a construir.')));
      return;
    }

    double multiplicadorMaterial = 0;
    if (_materialSeleccionado == 'Estándar') multiplicadorMaterial = 600;
    if (_materialSeleccionado == 'Premium') multiplicadorMaterial = 900;
    if (_materialSeleccionado == 'Lujo') multiplicadorMaterial = 1400;

    final double costoBase = m2Construir * multiplicadorMaterial;
    final double costoAmbientes = _ambientesSeleccionados.length * 1500.0;
    final double costoHabitaciones = _habitaciones * 1000.0;
    final double costoBanos = _banos * 1200.0;
    const double costoEstudios = 2500.0; // Costo fijo / oculto

    final double total = costoBase + costoAmbientes + costoHabitaciones + costoBanos + costoEstudios;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (modalContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(modalContext).viewInsets.bottom,
            left: 24, right: 24, top: 24,
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Resumen de Presupuesto', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                const SizedBox(height: 24),
                
                _buildSummaryItem('Costo Base (${m2Construir}m² x \$$multiplicadorMaterial)', '\$${costoBase.toStringAsFixed(2)}'),
                _buildSummaryItem('Ampliaciones y Ambientes (${_ambientesSeleccionados.length})', '\$${costoAmbientes.toStringAsFixed(2)}'),
                _buildSummaryItem('Cuartos ($_habitaciones) y Baños ($_banos)', '\$${(costoHabitaciones + costoBanos).toStringAsFixed(2)}'),
                _buildSummaryItem('Estudios de terreno y factibilidad', '\$${costoEstudios.toStringAsFixed(2)}'),
                const Divider(height: 32, thickness: 1),
                _buildSummaryItem('TOTAL ESTIMADO', '\$${total.toStringAsFixed(2)}', isBold: true),
                
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    // Aceptar presupuesto -> Activa pago guardando el total
                    modalContext.read<UserProvider>().acceptBudget(total);
                    Navigator.pop(modalContext); // Cierra modal
                    // Usar el contexto original de la pantalla para buscar el MainScreenState
                    context.findAncestorStateOfType<MainScreenState>()?.onItemTapped(3);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text('Comenzar Proyecto (Avanzar a Pago)'),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      }
    );
  }

  Widget _buildSummaryItem(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: isBold ? 18 : 14)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: isBold ? 18 : 14)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();

    if (userProvider.hasActiveProject) {
      // Estado de Presupuesto Aprobado
      return Scaffold(
        appBar: AppBar(title: const Text('Presupuesto Aprobado')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.green.shade200, width: 2)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Estado:', style: TextStyle(color: Colors.grey)),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(10)), child: const Text('Aprobado', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Ubicación del Proyecto:', style: TextStyle(fontWeight: FontWeight.bold)),
                const Text('Av. Principal 123, Sector Valle'),
                const SizedBox(height: 16),
                const Text('Detalles de Construcción:', style: TextStyle(fontWeight: FontWeight.bold)),
                const Text('• 120 M² de Construcción\n• Materiales Lujo\n• 3 Cuartos, 2 Baños\n• Salas integradas, Jardín'),
                const Divider(height: 48),
                _buildSummaryItem('Total Acordado:', '\$${userProvider.budgetTotal.toStringAsFixed(2)}', isBold: true),
                const SizedBox(height: 16),
                OutlinedButton.icon(onPressed: (){}, icon: const Icon(Icons.download), label: const Text('Descargar Contrato PDF')),
              ],
            ),
          )
        ),
      );
    }

    // Estado Nuevo / Formulario Interactivo
    return Scaffold(
      appBar: AppBar(title: const Text('Cotizar Proyecto')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Datos del Proyecto', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: _addressController, decoration: const InputDecoration(labelText: 'Ubicación del proyecto')),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: (){},
              icon: const Icon(Icons.upload_file),
              label: const Text('Adjuntar Plano / Foto (Opcional)'),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            ),
            
            const SizedBox(height: 32),
            const Text('Ambientes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: _ambientes.map((ambiente) {
                final isSelected = _ambientesSeleccionados.contains(ambiente);
                return FilterChip(
                  label: Text(ambiente),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                  checkmarkColor: AppTheme.primaryColor,
                  onSelected: (bool selected) {
                    setState(() {
                      if (selected) {
                        _ambientesSeleccionados.add(ambiente);
                      } else {
                        _ambientesSeleccionados.remove(ambiente);
                      }
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _habitaciones,
                    decoration: const InputDecoration(labelText: 'Habitaciones'),
                    items: [1, 2, 3, 4, 5].map((e) => DropdownMenuItem(value: e, child: Text(e.toString()))).toList(),
                    onChanged: (val) => setState(() => _habitaciones = val!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _banos,
                    decoration: const InputDecoration(labelText: 'Baños'),
                    items: [1, 2, 3, 4].map((e) => DropdownMenuItem(value: e, child: Text(e.toString()))).toList(),
                    onChanged: (val) => setState(() => _banos = val!),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
            const Text('Metros Cuadrados (m²)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: TextField(controller: _m2TerrenoController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'M2 Terreno'))),
                const SizedBox(width: 16),
                Expanded(child: TextField(controller: _m2ConstruirController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'M2 A Construir'))),
              ],
            ),

            const SizedBox(height: 32),
            const Text('Calidad de Materiales', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: ['Estándar', 'Premium', 'Lujo'].map((mat) {
                final isSelected = _materialSeleccionado == mat;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _materialSeleccionado = mat),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.primaryColor : Colors.white,
                        border: Border.all(color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        mat,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            // Detalles del material seleccionado
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: AppTheme.primaryColor, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _getMaterialDescription(_materialSeleccionado),
                      style: TextStyle(color: Colors.grey.shade800, height: 1.4, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
            const Text('Detalles Adicionales de la IA', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _adicionalesController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Características extras mencionadas a la IA (ej. Piscina, parrillero, domótica...)',
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: _calcularMostrarModal,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18)),
              child: const Text('Calcular Presupuesto', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
