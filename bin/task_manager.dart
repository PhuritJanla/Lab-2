import 'dart:io';
import 'package:task_manager/exceptions.dart';
import 'package:task_manager/result.dart';
import 'package:task_manager/storage.dart';
import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';

// Make main async to use await
Future<void> main(List<String> arguments) async {
  print('Welcome to Task Manager CLI!');
  await runApp();
}

Future<void> runApp() async {
  final manager = TaskManager();
  final List<Task> tasks = [];

  await loadTasksInto(tasks);

  while (true) {
    print('\n--------------------------------');
    print('1. Add Task');
    print('2. Edit Task');
    print('3. Search Tasks (by title)');
    print('4. Delete Task');
    print('5. List All Tasks');
    print('6. Save Tasks to JSON');
    print('7. Load Tasks from JSON');
    print('0. Exit');
    stdout.write('Enter your choice: ');
    final input = stdin.readLineSync();
    final choice = int.tryParse(input ?? '');

    switch (choice) {
      case 1:
        await addTaskInteractive(tasks, manager);
        break;
      case 2:
        await editTaskInteractive(tasks);
        break;
      case 3:
        searchTasksInteractive(tasks);
        break;
      case 4:
        deleteTaskInteractive(tasks);
        break;
      case 5:
        listTasks(tasks);
        break;
      case 6:
        await saveTasks(tasks);
        break;
      case 7:
        await loadTasksInto(tasks);
        break;
      case 0:
        print('Goodbye.');
        return;
      default:
        print('Invalid choice.');
    }
  }
}

//load tasks from JSON
Future<void> loadTasksInto(List<Task> tasks) async {
  final storage = TaskStorage('tasks.json');
  final loadedTasks = await storage.loadTasks();
  tasks.clear();
  tasks.addAll(loadedTasks);
  print('Loaded ${loadedTasks.length} tasks from storage.');
}

//save tasks to JSON
Future<void> saveTasks(List<Task> tasks) async {
  final storage = TaskStorage('tasks.json');
  final success = await storage.saveTasks(tasks);
  if (success) {
    print('Tasks saved successfully.');
  } else {
    print('Failed to save tasks.');
  }
}

//add task interactively
Future<void> addTaskInteractive(List<Task> tasks, TaskManager manager) async {
  stdout.write('Enter task ID: ');
  final id = stdin.readLineSync() ?? '';
  stdout.write('Enter task title: ');
  final title = stdin.readLineSync() ?? '';
  stdout.write('Enter task description (optional): ');
  final description = stdin.readLineSync();
  stdout.write('Enter due date (YYYY-MM-DD) (optional): ');
  final dueDateInput = stdin.readLineSync();
  DateTime? dueDate;
  if (dueDateInput != null && dueDateInput.isNotEmpty) {
    dueDate = DateTime.tryParse(dueDateInput);
    if (dueDate == null) {
      print('Invalid date format. Skipping due date.');
    }
  }

  final newTask = Task(id: id, title: title, description: "", dueDate: dueDate);

  final result = manager.addTaskSafe(newTask);
  if (result is Success) {
    tasks.add(newTask);
    print('Task added successfully.');
  } else if (result is Failure) {
    print('Failed to add task: ${result.message}');
  }
}

//edit task interactively
Future<void> editTaskInteractive(List<Task> tasks) async {
  stdout.write('Enter task ID to edit: ');
  final id = stdin.readLineSync() ?? '';
  final taskIndex = tasks.indexWhere((t) => t.id == id);
  if (taskIndex == -1) {
    print('Task with ID "$id" not found.');
    return;
  }

  final old = tasks[taskIndex];

  stdout.write('Enter new title (leave blank to keep "${old.title}"): ');
  final newTitle = stdin.readLineSync();
  final title = (newTitle != null && newTitle.isNotEmpty)
      ? newTitle
      : old.title;

  stdout.write('Enter new description (leave blank to keep current): ');
  final newDescription = stdin.readLineSync();
  final description = (newDescription != null && newDescription.isNotEmpty)
      ? newDescription
      : old.description;

  stdout.write(
    'Enter new due date (YYYY-MM-DD) (leave blank to keep current): ',
  );
  final newDueDateInput = stdin.readLineSync();
  DateTime? dueDate = old.dueDate;
  if (newDueDateInput != null && newDueDateInput.isNotEmpty) {
    final parsed = DateTime.tryParse(newDueDateInput);
    if (parsed != null) {
      dueDate = parsed;
    } else {
      print('Invalid date format. Keeping current due date.');
    }
  }

  tasks[taskIndex] = Task(
    id: old.id,
    title: title,
    description: description,
    dueDate: dueDate,
  );

  print('Task updated successfully.');
}

//search tasks interactively
void searchTasksInteractive(List<Task> tasks) {
  stdout.write('Enter search keyword: ');
  final keyword = stdin.readLineSync() ?? '';
  if (keyword.trim().isEmpty) {
    print('Empty keyword.');
    return;
  }
  final q = keyword.toLowerCase();
  final results = tasks
      .where((t) => (t.title ?? '').toLowerCase().contains(q))
      .toList();
  if (results.isEmpty) {
    print('No tasks found matching "$keyword".');
  } else {
    print('Found ${results.length} task(s):');
    for (var task in results) {
      print(task);
    }
  }
}

//delete task interactively
void deleteTaskInteractive(List<Task> tasks) {
  stdout.write('Enter task ID to delete: ');
  final id = stdin.readLineSync() ?? '';
  final taskIndex = tasks.indexWhere((t) => t.id == id);
  if (taskIndex == -1) {
    print('Task with ID "$id" not found.');
    return;
  }
  tasks.removeAt(taskIndex);
  print('Task deleted successfully.');
}

//list all tasks
void listTasks(List<Task> tasks) {
  if (tasks.isEmpty) {
    print('No tasks available.');
    return;
  }
  print('Listing all tasks:');
  for (var task in tasks) {
    print(task);
  }
}
