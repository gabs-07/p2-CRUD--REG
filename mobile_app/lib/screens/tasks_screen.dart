import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../widgets/task_form_dialog.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final TaskService _taskService = TaskService();
  late Future<List<Task>> _tasksFuture;

  @override
  void initState() {
    super.initState();
    _tasksFuture = _taskService.getTasks();
  }

  void _refresh() {
    setState(() {
      _tasksFuture = _taskService.getTasks();
    });
  }

  Future<void> _createTask() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const TaskFormDialog(),
    );
    if (result == null) return;

    try {
      await _taskService.createTask(
        title: result['title']!,
        description: result['description']!.isEmpty ? null : result['description'],
      );
      _refresh();
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _editTask(Task task) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => TaskFormDialog(task: task),
    );
    if (result == null) return;

    try {
      await _taskService.updateTask(
        task.copyWith(
          title: result['title'],
          description: result['description']!.isEmpty ? null : result['description'],
        ),
      );
      _refresh();
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _toggleCompleted(Task task) async {
    try {
      await _taskService.updateTask(task.copyWith(completed: !task.completed));
      _refresh();
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _deleteTask(Task task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text('¿Seguro que deseas eliminar "${task.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await _taskService.deleteTask(task.id);
      _refresh();
    } catch (e) {
      _showError(e);
    }
  }

  void _showError(Object e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Tareas')),
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: FutureBuilder<List<Task>>(
          future: _tasksFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  snapshot.error.toString().replaceFirst('Exception: ', ''),
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }
            final tasks = snapshot.data ?? [];
            if (tasks.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 120),
                  Icon(Icons.inbox, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Center(child: Text('No tienes tareas todavía')),
                ],
              );
            }
            return ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return Dismissible(
                  key: ValueKey(task.id),
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (_) async {
                    await _deleteTask(task);
                    return false; // la lista se recarga via _refresh()
                  },
                  child: ListTile(
                    leading: Checkbox(
                      value: task.completed,
                      onChanged: (_) => _toggleCompleted(task),
                    ),
                    title: Text(
                      task.title,
                      style: task.completed
                          ? const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey)
                          : null,
                    ),
                    subtitle: task.description != null && task.description!.isNotEmpty
                        ? Text(task.description!)
                        : null,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blueGrey),
                          onPressed: () => _editTask(task),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () => _deleteTask(task),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createTask,
        child: const Icon(Icons.add),
      ),
    );
  }
}
