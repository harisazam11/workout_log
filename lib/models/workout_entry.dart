import 'package:hive/hive.dart';

/// A single workout log entry.
///
/// This model is stored locally using Hive, a lightweight, encrypted-capable
/// NoSQL database for Flutter/Dart. Hive stores data as binary files on the
/// device, and (see main.dart) the box is opened with an AES-256 encryption
/// cipher derived from a key held in secure storage.
class WorkoutEntry extends HiveObject {
  final String id;
  String exerciseName;
  int sets;
  int reps;
  double weightKg;
  DateTime date;
  String notes;

  WorkoutEntry({
    required this.id,
    required this.exerciseName,
    required this.sets,
    required this.reps,
    required this.weightKg,
    required this.date,
    this.notes = '',
  });

  WorkoutEntry copyWith({
    String? exerciseName,
    int? sets,
    int? reps,
    double? weightKg,
    DateTime? date,
    String? notes,
  }) {
    return WorkoutEntry(
      id: id,
      exerciseName: exerciseName ?? this.exerciseName,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weightKg: weightKg ?? this.weightKg,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }
}

/// Manual Hive TypeAdapter for WorkoutEntry.
///
/// Written by hand (instead of via `hive_generator` + `build_runner`) so the
/// project builds with a plain `flutter pub get` and no code-generation step.
/// Field order below defines the binary layout — if you add fields later,
/// append new indices rather than reordering existing ones.
class WorkoutEntryAdapter extends TypeAdapter<WorkoutEntry> {
  @override
  final int typeId = 0;

  @override
  WorkoutEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkoutEntry(
      id: fields[0] as String,
      exerciseName: fields[1] as String,
      sets: fields[2] as int,
      reps: fields[3] as int,
      weightKg: fields[4] as double,
      date: fields[5] as DateTime,
      notes: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, WorkoutEntry obj) {
    writer
      ..writeByte(7) // number of fields
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.exerciseName)
      ..writeByte(2)
      ..write(obj.sets)
      ..writeByte(3)
      ..write(obj.reps)
      ..writeByte(4)
      ..write(obj.weightKg)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(obj.notes);
  }
}
