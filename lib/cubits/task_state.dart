import '../models/task_model.dart';

/// App State (Global State) dengan sealed class Dart 3.
/// Keempat subclass sengaja berada dalam SATU library agar
/// `switch (state)` pada UI bersifat exhaustive.
enum TaskFilter { semua, selesai, belumSelesai }

extension TaskFilterX on TaskFilter {
  String get label => switch (this) {
        TaskFilter.semua => 'Semua',
        TaskFilter.selesai => 'Selesai',
        TaskFilter.belumSelesai => 'Belum Selesai',
      };
}

sealed class TaskState {
  const TaskState();
}

final class TaskInitial extends TaskState {
  const TaskInitial();
}

final class TaskLoading extends TaskState {
  const TaskLoading();
}

/// State sukses. Semua angka statistik SUDAH dihitung di TaskCubit,
/// sehingga widget hanya membaca dan merender (zero business logic).
final class TaskLoaded extends TaskState {
  final List<Task> tasks; // sudah terfilter, siap dirender
  final TaskFilter filter;
  final int totalAll;
  final int completedAll;
  final int pendingAll;
  final int progressPercent; // 0..100

  const TaskLoaded({
    required this.tasks,
    required this.filter,
    required this.totalAll,
    required this.completedAll,
    required this.pendingAll,
    required this.progressPercent,
  });
}

final class TaskError extends TaskState {
  final String message;
  const TaskError(this.message);
}
