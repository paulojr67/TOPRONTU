import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'providers/app_provider.dart';
import 'utils/app_theme.dart';
import 'screens/home_screen.dart';

// Domain entities imports
import 'domain/entities/pedi_assessment.dart';
import 'domain/entities/sensory_assessment.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for web
  await Hive.initFlutter();
  
  // Register Hive adapters for assessments
  _registerHiveAdapters();
  
  // Open Hive boxes
  await Hive.openBox<String>('patients');
  await Hive.openBox<String>('sessions');
  await Hive.openBox<String>('familyRecords');
  await Hive.openBox('pediAssessments');
  await Hive.openBox('sensoryAssessments');
  
  runApp(const ProntuTOApp());
}

void _registerHiveAdapters() {
  // PEDI Assessment adapters
  if (!Hive.isAdapterRegistered(20)) {
    Hive.registerAdapter(FunctionalSkillItemAdapter());
  }
  if (!Hive.isAdapterRegistered(21)) {
    Hive.registerAdapter(FunctionalSkillsDomainAdapter());
  }
  if (!Hive.isAdapterRegistered(22)) {
    Hive.registerAdapter(CaregiverAssistanceItemAdapter());
  }
  if (!Hive.isAdapterRegistered(23)) {
    Hive.registerAdapter(CaregiverAssistanceDomainAdapter());
  }
  if (!Hive.isAdapterRegistered(24)) {
    Hive.registerAdapter(EnvironmentModificationItemAdapter());
  }
  if (!Hive.isAdapterRegistered(25)) {
    Hive.registerAdapter(PediAssessmentAdapter());
  }
  
  // Sensory Assessment adapters
  if (!Hive.isAdapterRegistered(30)) {
    Hive.registerAdapter(SensoryItemMetadataAdapter());
  }
  if (!Hive.isAdapterRegistered(31)) {
    Hive.registerAdapter(SensoryQuestionItemAdapter());
  }
  if (!Hive.isAdapterRegistered(32)) {
    Hive.registerAdapter(SensorySectionAdapter());
  }
  if (!Hive.isAdapterRegistered(33)) {
    Hive.registerAdapter(QuadrantResultAdapter());
  }
  if (!Hive.isAdapterRegistered(34)) {
    Hive.registerAdapter(SystemResultAdapter());
  }
  if (!Hive.isAdapterRegistered(35)) {
    Hive.registerAdapter(SensoryAssessmentAdapter());
  }
}

class ProntuTOApp extends StatelessWidget {
  const ProntuTOApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => PatientProvider()),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
        ChangeNotifierProvider(create: (_) => FamilyRecordProvider()),
      ],
      child: MaterialApp(
        title: 'ProntuTO',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
