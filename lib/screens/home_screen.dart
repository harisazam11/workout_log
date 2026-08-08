import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../main.dart';
import '../models/workout_entry.dart';
import 'add_edit_workout_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Box<WorkoutEntry> get _box => Hive.box<WorkoutEntry>(kWorkoutBoxName);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workout Log')),
      body: ValueListenableBuilder<Box<WorkoutEntry>>(
        valueListenable: _box.listenable(),
        builder: (context, box, _) {
          final entries = box.values.toList()
            ..sort((a, b) => b.date.compareTo(a.date));

          if (entries.isEmpty) {
            return _EmptyState(onAdd: () => _openAddEdit(context));
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              // Responsive: single column on phones, multi-column grid on
              // wider screens (tablets / foldables / desktop window).
              final isWide = constraints.maxWidth > 600;

              if (!isWide) {
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: entries.length,
                  itemBuilder: (context, index) => _WorkoutCard(
                    entry: entries[index],
                    onTap: () => _openAddEdit(context, entry: entries[index]),
                    onDelete: () => _confirmDelete(context, entries[index]),
                  ),
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate:
                    const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 420,
                  mainAxisExtent: 160,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: entries.length,
                itemBuilder: (context, index) => _WorkoutCard(
                  entry: entries[index],
                  onTap: () => _openAddEdit(context, entry: entries[index]),
                  onDelete: () => _confirmDelete(context, entries[index]),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddEdit(context),
        icon: const Icon(Icons.add),
        label: const Text('Log workout'),
      ),
    );
  }

  void _openAddEdit(BuildContext context, {WorkoutEntry? entry}) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddEditWorkoutScreen(entry: entry)),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WorkoutEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete entry?'),
        content: Text(
          'This will permanently delete "${entry.exerciseName}" from '
          '${DateFormat.yMMMd().format(entry.date)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await entry.delete();
    }
  }
}

class _WorkoutCard extends StatelessWidget {
  final WorkoutEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _WorkoutCard({
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.exerciseName,
                      style: Theme.of(context).textTheme.titleLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onDelete,
                    tooltip: 'Delete',
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat.yMMMd().format(entry.date),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _StatChip(label: '${entry.sets} sets'),
                  _StatChip(label: '${entry.reps} reps'),
                  _StatChip(
                    label: '${entry.weightKg.toStringAsFixed(1)} kg',
                  ),
                ],
              ),
              if (entry.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  entry.notes,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  const _StatChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fitness_center,
              size: 72,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No workouts logged yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap the button below to log your first exercise.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Log workout'),
            ),
          ],
        ),
      ),
    );
  }
}
