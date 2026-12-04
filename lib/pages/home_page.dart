import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/task_cubit.dart';
import '../cubits/task_state.dart';
import '../widgets/add_task_sheet.dart';
import 'statistics_page.dart';
import 'task_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // LOCAL STATE: hanya indeks tab. Data tugas TIDAK pernah disimpan di sini.
  int _tabIndex = 0;

  static const _titles = ['Daftar Tugas', 'Statistik Produktivitas'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_tabIndex]),
        actions: [
          IconButton(
            tooltip: 'Simulasi Gagal Muat',
            icon: const Icon(Icons.bug_report_outlined),
            onPressed: () => context.read<TaskCubit>().simulateLoadFailure(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      // IndexedStack menjaga kedua layar tetap mounted, sehingga statistik
      // berubah real-time saat checkbox dicentang tanpa navigasi ulang.
      body: IndexedStack(
        index: _tabIndex,
        children: const [TaskListPage(), StatisticsPage()],
      ),
      floatingActionButton: BlocBuilder<TaskCubit, TaskState>(
        builder: (context, state) => state is TaskLoaded
            ? FloatingActionButton.extended(
                onPressed: () => showAddTaskSheet(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Tambah Tugas'),
              )
            : const SizedBox.shrink(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt_rounded),
            label: 'Daftar',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Statistik',
          ),
        ],
      ),
    );
  }
}
