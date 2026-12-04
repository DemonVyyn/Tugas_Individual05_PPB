import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/task_cubit.dart';
import '../cubits/task_state.dart';
import '../models/task_model.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_tile.dart';

class TaskListPage extends StatelessWidget {
  const TaskListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskCubit, TaskState>(
      // SIDE-EFFECT: SnackBar HANYA di listener. Tidak pernah di builder,
      // sehingga tidak muncul berulang kali saat widget rebuild.
      listener: (context, state) {
        if (state is TaskError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red.shade700,
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 3),
              ),
            );
        }
      },
      // OUTPUT UI: exhaustive switch (Dart 3 sealed class + pattern matching).
      builder: (context, state) => switch (state) {
        TaskInitial() => const Center(
            child: Text('Inisialisasi TaskFlow...'),
          ),
        TaskLoading() => const _LoadingView(),
        TaskLoaded(
          tasks: final tasks,
          filter: final filter,
          totalAll: final totalAll,
          completedAll: final completedAll,
        ) =>
          _LoadedView(
            tasks: tasks,
            filter: filter,
            totalAll: totalAll,
            completedAll: completedAll,
          ),
        TaskError(message: final message) => _ErrorView(message: message),
      },
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Memuat daftar tugas perkuliahan...'),
        ],
      ),
    );
  }
}

class _LoadedView extends StatelessWidget {
  final List<Task> tasks;
  final TaskFilter filter;
  final int totalAll;
  final int completedAll;

  const _LoadedView({
    required this.tasks,
    required this.filter,
    required this.totalAll,
    required this.completedAll,
  });

  Widget _filterChip(BuildContext context, TaskFilter value) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(value.label),
        selected: filter == value,
        onSelected: (_) => context.read<TaskCubit>().filterByStatus(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _filterChip(context, TaskFilter.semua),
              _filterChip(context, TaskFilter.selesai),
              _filterChip(context, TaskFilter.belumSelesai),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            '$completedAll dari $totalAll tugas selesai • filter: ${filter.label}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Expanded(
          child: tasks.isEmpty
              ? EmptyState(
                  message: filter == TaskFilter.semua
                      ? 'Tekan tombol "Tambah Tugas" untuk membuat tugas pertama Anda.'
                      : 'Tidak ada tugas pada filter "${filter.label}".',
                )
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: tasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 2),
                  itemBuilder: (context, index) => TaskTile(task: tasks[index]),
                ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;

  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 88, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              'Gagal memuat tugas',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.tonalIcon(
              onPressed: () => context.read<TaskCubit>().retryLoad(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
