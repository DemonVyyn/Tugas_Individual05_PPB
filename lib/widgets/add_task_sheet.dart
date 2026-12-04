import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/task_cubit.dart';
import '../models/task_model.dart';

/// LOCAL STATE murni: GlobalKey<FormState> + TextEditingController +
/// pilihan prioritas. Tidak ada manipulasi daftar tugas di berkas ini.
Future<void> showAddTaskSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const AddTaskSheet(),
  );
}

class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  TaskPriority _priority = TaskPriority.medium;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  static const _priorityItems = [
    DropdownMenuItem<TaskPriority>(
      value: TaskPriority.high,
      child: Text('Tinggi'),
    ),
    DropdownMenuItem<TaskPriority>(
      value: TaskPriority.medium,
      child: Text('Sedang'),
    ),
    DropdownMenuItem<TaskPriority>(
      value: TaskPriority.low,
      child: Text('Rendah'),
    ),
  ];

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    // Setelah valid, data dilempar ke Cubit. UI tidak menyimpan list apa pun.
    context.read<TaskCubit>().addTask(_titleController.text, _priority);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tambah Tugas Baru',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Judul tugas',
                hintText: 'Minimal 5 karakter',
                prefixIcon: Icon(Icons.edit_note_rounded),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Judul tidak boleh kosong';
                if (text.length < 5) return 'Judul minimal 5 karakter';
                return null;
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<TaskPriority>(
              value: _priority,
              items: _priorityItems,
              decoration: const InputDecoration(
                labelText: 'Prioritas',
                prefixIcon: Icon(Icons.flag_outlined),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) =>
                  setState(() => _priority = value ?? TaskPriority.medium),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Simpan Tugas'),
            ),
          ],
        ),
      ),
    );
  }
}
