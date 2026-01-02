import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/models.dart';

class DatabaseService {
  static const String _patientsBox = 'patients';
  static const String _sessionsBox = 'sessions';
  static const String _familyRecordsBox = 'familyRecords';

  static Future<void> initialize() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(_patientsBox);
    await Hive.openBox<String>(_sessionsBox);
    await Hive.openBox<String>(_familyRecordsBox);
  }

  // === PATIENTS ===
  static Box<String> get _patients => Hive.box<String>(_patientsBox);

  static Future<void> savePatient(Patient patient) async {
    await _patients.put(patient.id, jsonEncode(patient.toJson()));
  }

  static Future<void> deletePatient(String id) async {
    await _patients.delete(id);
    // Also delete related sessions and family records
    final sessions = getAllSessions().where((s) => s.patientId == id);
    for (final session in sessions) {
      await deleteSession(session.id);
    }
    final records = getAllFamilyRecords().where((r) => r.patientId == id);
    for (final record in records) {
      await deleteFamilyRecord(record.id);
    }
  }

  static Patient? getPatient(String id) {
    final json = _patients.get(id);
    if (json == null) return null;
    return Patient.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  static List<Patient> getAllPatients() {
    return _patients.values
        .map((json) => Patient.fromJson(jsonDecode(json) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  static Patient? getPatientByFamilyCode(String code) {
    try {
      return getAllPatients().firstWhere((p) => p.familyAccessCode == code);
    } catch (_) {
      return null;
    }
  }

  // === SESSIONS ===
  static Box<String> get _sessions => Hive.box<String>(_sessionsBox);

  static Future<void> saveSession(TherapySession session) async {
    await _sessions.put(session.id, jsonEncode(session.toJson()));
  }

  static Future<void> deleteSession(String id) async {
    await _sessions.delete(id);
  }

  static TherapySession? getSession(String id) {
    final json = _sessions.get(id);
    if (json == null) return null;
    return TherapySession.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  static List<TherapySession> getAllSessions() {
    return _sessions.values
        .map((json) => TherapySession.fromJson(jsonDecode(json) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.sessionDate.compareTo(a.sessionDate));
  }

  static List<TherapySession> getSessionsForPatient(String patientId) {
    return getAllSessions()
        .where((s) => s.patientId == patientId)
        .toList();
  }

  // === FAMILY RECORDS ===
  static Box<String> get _familyRecords => Hive.box<String>(_familyRecordsBox);

  static Future<void> saveFamilyRecord(FamilyRecord record) async {
    await _familyRecords.put(record.id, jsonEncode(record.toJson()));
  }

  static Future<void> deleteFamilyRecord(String id) async {
    await _familyRecords.delete(id);
  }

  static FamilyRecord? getFamilyRecord(String id) {
    final json = _familyRecords.get(id);
    if (json == null) return null;
    return FamilyRecord.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  static List<FamilyRecord> getAllFamilyRecords() {
    return _familyRecords.values
        .map((json) => FamilyRecord.fromJson(jsonDecode(json) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.recordDate.compareTo(a.recordDate));
  }

  static List<FamilyRecord> getRecordsForPatient(String patientId) {
    return getAllFamilyRecords()
        .where((r) => r.patientId == patientId)
        .toList();
  }

  static List<FamilyRecord> getUnviewedRecordsForPatient(String patientId) {
    return getRecordsForPatient(patientId)
        .where((r) => !r.viewedByTherapist)
        .toList();
  }

  static Future<void> markRecordAsViewed(String id) async {
    final record = getFamilyRecord(id);
    if (record != null) {
      await saveFamilyRecord(record.copyWith(viewedByTherapist: true));
    }
  }

  // === STATISTICS ===
  
  /// Calcula a curva de aprendizado para um paciente em um objetivo específico
  static List<Map<String, dynamic>> getLearningCurve(
    String patientId,
    TherapeuticGoal goal,
  ) {
    final sessions = getSessionsForPatient(patientId)
      ..sort((a, b) => a.sessionDate.compareTo(b.sessionDate));

    final curve = <Map<String, dynamic>>[];

    for (final session in sessions) {
      final goalActivities = session.activities
          .where((a) => a.goal == goal && a.completed && a.assistanceLevel != null)
          .toList();

      if (goalActivities.isNotEmpty) {
        final avgScore = goalActivities.fold<double>(
              0,
              (sum, a) => sum + (a.assistanceLevel?.score ?? 0),
            ) /
            goalActivities.length;

        curve.add({
          'date': session.sessionDate,
          'score': avgScore,
          'sessionId': session.id,
          'activitiesCount': goalActivities.length,
        });
      }
    }

    return curve;
  }

  /// Estatísticas gerais de um paciente
  static Map<String, dynamic> getPatientStats(String patientId) {
    final sessions = getSessionsForPatient(patientId);
    final familyRecords = getRecordsForPatient(patientId);

    if (sessions.isEmpty) {
      return {
        'totalSessions': 0,
        'averageScore': 0.0,
        'independenceRate': 0.0,
        'totalActivities': 0,
        'crisisCount': 0,
        'lastSession': null,
      };
    }

    final allActivities = sessions.expand((s) => s.activities).toList();
    final completedActivities = allActivities.where((a) => a.completed).toList();

    final avgScore = completedActivities.isEmpty
        ? 0.0
        : completedActivities.fold<double>(
              0,
              (sum, a) => sum + (a.assistanceLevel?.score ?? 0),
            ) /
            completedActivities.length;

    final independentCount = completedActivities
        .where((a) => a.assistanceLevel == AssistanceLevel.independent)
        .length;

    final independenceRate = completedActivities.isEmpty
        ? 0.0
        : (independentCount / completedActivities.length) * 100;

    final crisisCount = familyRecords
        .where((r) => r.type == FamilyRecordType.crisis)
        .length;

    return {
      'totalSessions': sessions.length,
      'averageScore': avgScore,
      'independenceRate': independenceRate,
      'totalActivities': completedActivities.length,
      'crisisCount': crisisCount,
      'lastSession': sessions.first.sessionDate,
    };
  }
}
