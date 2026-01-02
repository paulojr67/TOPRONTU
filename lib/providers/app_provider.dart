import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/database_service.dart';

enum AppMode {
  therapist, // Modo terapeuta
  family, // Modo família
}

class AppProvider extends ChangeNotifier {
  AppMode _currentMode = AppMode.therapist;
  Patient? _selectedPatient;
  Patient? _familyPatient; // Paciente acessado pela família
  bool _isLoading = false;

  AppMode get currentMode => _currentMode;
  Patient? get selectedPatient => _selectedPatient;
  Patient? get familyPatient => _familyPatient;
  bool get isLoading => _isLoading;

  void setMode(AppMode mode) {
    _currentMode = mode;
    notifyListeners();
  }

  void selectPatient(Patient? patient) {
    _selectedPatient = patient;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Login da família com código
  bool familyLogin(String code) {
    final patient = DatabaseService.getPatientByFamilyCode(code);
    if (patient != null) {
      _familyPatient = patient;
      _currentMode = AppMode.family;
      notifyListeners();
      return true;
    }
    return false;
  }

  void familyLogout() {
    _familyPatient = null;
    _currentMode = AppMode.therapist;
    notifyListeners();
  }
}

class PatientProvider extends ChangeNotifier {
  List<Patient> _patients = [];
  bool _isLoading = false;

  List<Patient> get patients => _patients;
  bool get isLoading => _isLoading;

  Future<void> loadPatients() async {
    _isLoading = true;
    notifyListeners();

    _patients = DatabaseService.getAllPatients();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addPatient(Patient patient) async {
    await DatabaseService.savePatient(patient);
    await loadPatients();
  }

  Future<void> updatePatient(Patient patient) async {
    await DatabaseService.savePatient(patient);
    await loadPatients();
  }

  Future<void> deletePatient(String id) async {
    await DatabaseService.deletePatient(id);
    await loadPatients();
  }

  Patient? getPatientById(String id) {
    try {
      return _patients.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}

class SessionProvider extends ChangeNotifier {
  List<TherapySession> _sessions = [];
  bool _isLoading = false;

  List<TherapySession> get sessions => _sessions;
  bool get isLoading => _isLoading;

  Future<void> loadSessions() async {
    _isLoading = true;
    notifyListeners();

    _sessions = DatabaseService.getAllSessions();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadSessionsForPatient(String patientId) async {
    _isLoading = true;
    notifyListeners();

    _sessions = DatabaseService.getSessionsForPatient(patientId);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addSession(TherapySession session) async {
    await DatabaseService.saveSession(session);
    await loadSessions();
  }

  Future<void> updateSession(TherapySession session) async {
    await DatabaseService.saveSession(session);
    await loadSessions();
  }

  Future<void> deleteSession(String id) async {
    await DatabaseService.deleteSession(id);
    await loadSessions();
  }

  List<TherapySession> getSessionsForPatient(String patientId) {
    return _sessions.where((s) => s.patientId == patientId).toList();
  }
}

class FamilyRecordProvider extends ChangeNotifier {
  List<FamilyRecord> _records = [];
  bool _isLoading = false;

  List<FamilyRecord> get records => _records;
  bool get isLoading => _isLoading;

  Future<void> loadRecords() async {
    _isLoading = true;
    notifyListeners();

    _records = DatabaseService.getAllFamilyRecords();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadRecordsForPatient(String patientId) async {
    _isLoading = true;
    notifyListeners();

    _records = DatabaseService.getRecordsForPatient(patientId);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addRecord(FamilyRecord record) async {
    await DatabaseService.saveFamilyRecord(record);
    await loadRecords();
  }

  Future<void> deleteRecord(String id) async {
    await DatabaseService.deleteFamilyRecord(id);
    await loadRecords();
  }

  Future<void> markAsViewed(String id) async {
    await DatabaseService.markRecordAsViewed(id);
    await loadRecords();
  }

  List<FamilyRecord> getUnviewedRecords(String patientId) {
    return _records
        .where((r) => r.patientId == patientId && !r.viewedByTherapist)
        .toList();
  }

  int getUnviewedCount(String patientId) {
    return getUnviewedRecords(patientId).length;
  }
}
