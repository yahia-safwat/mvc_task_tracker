import 'package:flutter/material.dart';
import '../controller/task_controller.dart';
import '../model/task_model.dart';
import 'task_form_view.dart';

class TaskListView extends StatefulWidget {
  const TaskListView({super.key});

  @override
  State<TaskListView> createState() => _TaskListViewState();
}

class _TaskListViewState extends State<TaskListView> {
  // Instantiate the Controller.
  final TaskController _controller = TaskController();

  @override
  void initState() {
    super.initState();
    // Listen to changes in the controller to rebuild the UI
    _controller.addListener(_onControllerChange);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChange);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerChange() {
    setState(() {});
  }

  Future<void> _navigateToForm({Task? task}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TaskFormView(task: task)),
    );

    if (result != null && result is Map) {
      if (task == null) {
        // Add new task
        _controller.addTask(result['title'], result['description']);
      } else {
        // Update existing task
        final updatedTask = task.copyWith(
          title: result['title'],
          description: result['description'],
        );
        _controller.updateTask(updatedTask);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sort tasks: Incomplete first, then by ID (creation time roughly)
    final tasks = List<Task>.from(_controller.tasks);
    tasks.sort((a, b) {
      if (a.isCompleted == b.isCompleted) return 0;
      return a.isCompleted ? 1 : -1;
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('MVC Task Tracker'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: tasks.isEmpty
          ? Center(
              child: Text(
                'No tasks yet.\nTap + to add one.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            )
          : ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return Dismissible(
                  key: Key(task.id),
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  direction: DismissDirection.endToStart,
                  onDismissed: (direction) {
                    _controller.deleteTask(task.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Task "${task.title}" deleted')),
                    );
                  },
                  child: ListTile(
                    leading: Checkbox(
                      value: task.isCompleted,
                      onChanged: (value) {
                        _controller.toggleTaskStatus(task.id);
                      },
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.isCompleted ? Colors.grey : null,
                      ),
                    ),
                    subtitle: task.description.isNotEmpty
                        ? Text(
                            task.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : null,
                    onTap: () => _navigateToForm(task: task),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
