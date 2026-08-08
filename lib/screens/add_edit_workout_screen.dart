import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../main.dart';
import '../models/workout_entry.dart';

/// Form screen used for BOTH creating a new entry and editing an existing
/// one. Pass [entry] to edit; leave it null to create.
class AddEditWorkoutScreen extends StatefulWidget {
  final WorkoutEntry? entry;
  const AddEditWorkoutScreen({super.key, this.entry});

  @override
  State<AddEditWorkoutScreen> createState() => _AddEditWorkoutScreenState();
}

class _AddEditWorkoutScreenState extends State<AddEditWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _setsController;
  late final TextEditingController _repsController;
  late final TextEditingController _weightController;
  late final TextEditingController _notesController;
  late DateTime _date;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _nameController = TextEditingController(text: e?.exerciseName ?? '');
    _setsController = TextEditingController(text: e?.sets.toString() ?? '');
    _repsController = TextEditingController(text: e?.reps.toString() ?? '');
    _weightController =
        TextEditingController(text: e?.weightKg.toString() ?? '');
    _notesController = TextEditingController(text: e?.notes ?? '');
    _date = e?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit workout' : 'Log workout'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            // Keeps the form a comfortable reading width on tablets/desktop
            // while still filling narrow phone screens.
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Exercise name',
                      hintText: 'e.g. Bench Press',
                    ),
                    validator: (value) => (value == null || value.trim().isEmpty)
                        ? 'Enter an exercise name'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _setsController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Sets'),
                          validator: _positiveIntValidator,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _repsController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Reps'),
                          validator: _positiveIntValidator,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _weightController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg)',
                      hintText: '0 for bodyweight',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a weight (use 0 for bodyweight)';
                      }
                      final parsed = double.tryParse(value);
                      if (parsed == null || parsed < 0) {
                        return 'Enter a valid, non-negative number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _DatePickerField(
                    date: _date,
                    onChanged: (picked) => setState(() => _date = picked),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      hintText: 'How did it feel? Any adjustments?',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check),
                    label: Text(_isEditing ? 'Save changes' : 'Add entry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _positiveIntValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    final parsed = int.tryParse(value);
    if (parsed == null || parsed <= 0) return 'Enter a whole number > 0';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final box = Hive.box<WorkoutEntry>(kWorkoutBoxName);

    if (_isEditing) {
      final updated = widget.entry!.copyWith(
        exerciseName: _nameController.text.trim(),
        sets: int.parse(_setsController.text),
        reps: int.parse(_repsController.text),
        weightKg: double.parse(_weightController.text),
        date: _date,
        notes: _notesController.text.trim(),
      );
      await widget.entry!.delete();
      await box.put(updated.id, updated);
    } else {
      final newEntry = WorkoutEntry(
        id: const Uuid().v4(),
        exerciseName: _nameController.text.trim(),
        sets: int.parse(_setsController.text),
        reps: int.parse(_repsController.text),
        weightKg: double.parse(_weightController.text),
        date: _date,
        notes: _notesController.text.trim(),
      );
      await box.put(newEntry.id, newEntry);
    }

    if (mounted) Navigator.of(context).pop();
  }
}

class _DatePickerField extends StatelessWidget {
  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  const _DatePickerField({required this.date, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2000),
          lastDate: DateTime.now().add(const Duration(days: 1)),
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Date',
          suffixIcon: Icon(Icons.calendar_today),
        ),
        child: Text(DateFormat.yMMMd().format(date)),
      ),
    );
  }
}
