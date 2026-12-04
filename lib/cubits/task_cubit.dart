import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/task_model.dart';
import 'task_state.dart';

/// Satu-satunya tempat logika bisnis: CRUD, filter, dan hitung statistik.
/// Sengaja tidak bergantung pada lapisan widget / UI (UI-agnostic).
class TaskCubit extends Cubit<TaskState> {
  TaskCubit() : super(const TaskInitial());

  final List<Task> _allTasks = [];
  TaskFilter _filter = TaskFilter.semua;
  int _sequence = 0;

  /// INPUT: muat awal -> PROSES: jeda 1 detik -> OUTPUT: TaskLoaded.
  Future<void> loadInitialTasks() async {
    emit(const TaskLoading());
    await Future<void>.delayed(const Duration(seconds: 1));

    _allTasks
      ..clear()
      ..addAll(const [
        Task(
          id: 'seed-1',
          title: 'Praktikum 05',
          priority: TaskPriority.high,
          isDone: true,
        ),
        Task(
          id: 'seed-2',
          title: 'Implementasi TaskCubit',
          priority: TaskPriority.high,
        ),
        Task(
          id: 'seed-3',
          title: 'Tugas Pemrograman Perangkat Bergerak',
          priority: TaskPriority.medium,
        ),
        Task(
          id: 'seed-4',
          title: 'Demonstrasi Aplikasi',
          priority: TaskPriority.low,
        ),
      ]);
    _sequence = 4;
    _filter = TaskFilter.semua;
    _emitLoaded();
  }

  /// Dipakai tombol Retry pada Error State.
  Future<void> retryLoad() => loadInitialTasks();

  /// INPUT: tombol "Simulasi Gagal Muat" -> OUTPUT: TaskError.
  /// SnackBar-nya ditangani BlocListener, bukan di sini.
  void simulateLoadFailure() {
    emit(const TaskError(
      'Simulasi kegagalan: data tugas tidak dapat dimuat dari server.',
    ));
  }

  /// INPUT: form tambah tugas (validasi utama ada di Local State form).
  void addTask(String title, TaskPriority priority) {
    final cleanTitle = title.trim();
    if (cleanTitle.length < 5) return; // guard defensif di lapisan logika

    _sequence += 1;
    _allTasks.insert(
      0,
      Task(
        id: 'task-$_sequence-${DateTime.now().microsecondsSinceEpoch}',
        title: cleanTitle,
        priority: priority,
      ),
    );
    _emitLoaded();
  }

  void toggleTaskStatus(String id) {
    final index = _allTasks.indexWhere((task) => task.id == id);
    if (index == -1) return;
    _allTasks[index] = _allTasks[index].copyWith(
      isDone: !_allTasks[index].isDone,
    );
    _emitLoaded();
  }

  void deleteTask(String id) {
    _allTasks.removeWhere((task) => task.id == id);
    _emitLoaded();
  }

  void filterByStatus(TaskFilter filter) {
    _filter = filter;
    _emitLoaded();
  }

  void _emitLoaded() {
    final total = _allTasks.length;
    final completed = _allTasks.where((task) => task.isDone).length;
    final visible = switch (_filter) {
      TaskFilter.semua => List<Task>.of(_allTasks),
      TaskFilter.selesai => _allTasks.where((t) => t.isDone).toList(),
      TaskFilter.belumSelesai => _allTasks.where((t) => !t.isDone).toList(),
    };

    emit(TaskLoaded(
      tasks: List<Task>.unmodifiable(visible),
      filter: _filter,
      totalAll: total,
      completedAll: completed,
      pendingAll: total - completed,
      progressPercent: total == 0 ? 0 : ((completed / total) * 100).round(),
    ));
  }
}
