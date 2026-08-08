import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/workout_entry.dart';
import 'screens/home_screen.dart';

/// Name of the Hive box that stores workout entries.
const String kWorkoutBoxName = 'workout_entries';

/// Key under which the AES-256 cipher key is stored in the secure keystore.
const String kSecureKeyName = 'hive_encryption_key';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(WorkoutEntryAdapter());

  final encryptionKey = await _getOrCreateEncryptionKey();

  await Hive.openBox<WorkoutEntry>(
    kWorkoutBoxName,
    encryptionCipher: HiveAesCipher(encryptionKey),
  );

  runApp(const WorkoutLogApp());
}

/// Retrieves the AES-256 key used to encrypt the local Hive box from the
/// platform's secure storage (Android Keystore / iOS Keychain), generating
/// and persisting a new random key on first launch.
Future<List<int>> _getOrCreateEncryptionKey() async {
  const secureStorage = FlutterSecureStorage();
  final existing = await secureStorage.read(key: kSecureKeyName);

  if (existing != null) {
    return existing.split(',').map(int.parse).toList();
  }

  final newKey = Hive.generateSecureKey();
  await secureStorage.write(
    key: kSecureKeyName,
    value: newKey.join(','),
  );
  return newKey;
}

class WorkoutLogApp extends StatelessWidget {
  const WorkoutLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seedColor = const Color(0xFF3F51B5);

    return MaterialApp(
      title: 'Workout Log',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}

/// Small helper kept here (rather than a package) so the demo has zero
/// unnecessary dependencies. Unused now that uuid package handles IDs, but
/// left as a fallback random-id generator if you strip that package out.
String generateFallbackId() {
  final rand = Random.secure();
  return List.generate(16, (_) => rand.nextInt(16).toRadixString(16)).join();
}
