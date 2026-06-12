import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class UserProvider extends ChangeNotifier {
  bool _hasActiveProject = false;
  bool _pendingReservation = false;
  double _globalProgress = 15.0;
  double _budgetTotal = 185000.0;
  String _userName = 'Carlos Martínez';
  String _userEmail = 'carlos.m@example.com';
  bool _isLoading = false;
  final AuthService _authService = AuthService();

  bool get hasActiveProject => _hasActiveProject;
  bool get pendingReservation => _pendingReservation;
  double get globalProgress => _globalProgress;
  double get budgetTotal => _budgetTotal;
  String get userName => _userName;
  String get userEmail => _userEmail;
  bool get isLoading => _isLoading;

  // Actualizar datos del usuario
  void setUserData(String name, String email) {
    if (name.isNotEmpty) _userName = name;
    if (email.isNotEmpty) _userEmail = email;
    notifyListeners();
  }

  // Registro con API real (Actualizado)
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String telefono,
    required String direccion,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _authService.register(
        nombreCompleto: name,
        email: email,
        password: password,
        telefono: telefono,
        direccion: direccion,
      );
      
      _userName = response['user']?['name'] ?? name;
      _userEmail = response['user']?['email'] ?? email;
      _hasActiveProject = false;
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
  
  // Login con API real
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _authService.login(email, password);
      
      // Suponiendo que la API devuelve un objeto con 'name', 'email', etc.
      _userName = response['user']['name'] ?? 'Usuario';
      _userEmail = response['user']['email'] ?? email;
      _hasActiveProject = response['user']['hasActiveProject'] ?? false;
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow; // Lanzar para que la UI pueda mostrar el error
    }
  }

  // Login como usuario existente (Simulado/Mock actualizado)
  Future<void> loginAsActiveUser() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1)); // Simular latencia

    _hasActiveProject = true;
    _pendingReservation = false;
    _globalProgress = 30.0;
    
    _isLoading = false;
    notifyListeners();
  }

  // Login como usuario nuevo (Simulado/Mock actualizado)
  Future<void> loginAsNewUser() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1)); // Simular latencia

    _hasActiveProject = false;
    _pendingReservation = false;
    _globalProgress = 0.0;
    
    _isLoading = false;
    notifyListeners();
  }

  // Aceptar presupuesto manual
  void acceptBudget(double totalAcordado) {
    _budgetTotal = totalAcordado;
    _pendingReservation = true;
    notifyListeners();
  }

  // Simular pago de reserva exitoso
  void payReservation() {
    _pendingReservation = false;
    _hasActiveProject = true;
    _globalProgress = 0.0; // Inicia la obra con 0% de progreso lógicamente
    notifyListeners();
  }

  // Setter de progreso dinámico para reflejarse en Home y Mi Obra
  void setProgress(double val) {
    _globalProgress = val;
    notifyListeners();
  }

  // Cerrar sesión
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Notificar al backend y borrar SharedPreferences local
      await _authService.logout();
    } catch (e) {
      print("Error al cerrar sesión: $e");
    } finally {
      // 2. Limpiar el estado de las variables locales en memoria de la App
      _hasActiveProject = false;
      _pendingReservation = false;
      _globalProgress = 15.0; // Resetear a valor inicial
      _userName = 'Usuario Desconectado';
      _userEmail = '';
      _isLoading = false;
      notifyListeners();
    }
  }
}
