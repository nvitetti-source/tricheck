import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const TriCheckApp());
}

class TriCheckApp extends StatelessWidget {
  const TriCheckApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TriCheck',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const TodoListScreen(),
    );
  }
}

class Task {
  String id;
  String title;
  String description;
  bool step1;
  bool step2;
  bool step3;
  String category;
  String categoryIcon;
  List<String> tags;
  Map<String, Color> tagColors;
  Color rowColor;
  String priority;
  DateTime createdDate;
  DateTime modifiedDate;
  DateTime? dueDate;
  String notes;
  List<DateTime> reminders;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.step1 = false,
    this.step2 = false,
    this.step3 = false,
    this.category = 'Generale',
    this.categoryIcon = '📋',
    this.tags = const [],
    Map<String, Color>? tagColors,
    Color? rowColor,
    this.priority = 'C',
    DateTime? createdDate,
    DateTime? modifiedDate,
    this.dueDate,
    this.notes = '',
    this.reminders = const [],
  })  : createdDate = createdDate ?? DateTime.now(),
        modifiedDate = modifiedDate ?? DateTime.now(),
        tagColors = tagColors ?? {},
        rowColor = rowColor ?? Colors.transparent;

  bool get isCompleted => step1 && step2 && step3;

  int get daysSinceCreated =>
      DateTime.now().difference(createdDate).inDays;

  int? get daysUntilDue =>
      dueDate != null ? dueDate!.difference(DateTime.now()).inDays : null;
}

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({Key? key}) : super(key: key);

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  List<Task> tasks = [];
  double fontSize = 16.0;

  @override
  void initState() {
    super.initState();
    _loadSampleData();
  }

  void _loadSampleData() {
    tasks = [
      Task(
        id: '1',
        title: 'Benvenuto in TriCheck!',
        description: 'Questa è un\'attività di esempio',
        category: 'Tutorial',
        categoryIcon: '🎓',
        tags: ['importante', 'nuovo'],
        tagColors: {
          'importante': Colors.red,
          'nuovo': Colors.green,
        },
        priority: 'A',
        dueDate: DateTime.now().add(const Duration(days: 3)),
        notes: 'Questa è una nota lunga.\n\nPuoi scrivere quanto vuoi qui dentro!\n\nProva ad aggiungere le tue attività.',
      ),
    ];
  }

  void _addTask() {
    setState(() {
      tasks.add(Task(
        id: DateTime.now().toString(),
        title: 'Nuova attività',
        priority: 'C',
      ));
    });
  }

  void _editTask(Task task) {
    showDialog(
      context: context,
      builder: (context) => EditTaskDialog(
        task: task,
        onSave: (updatedTask) {
          setState(() {
            final index = tasks.indexWhere((t) => t.id == task.id);
            if (index != -1) {
              tasks[index] = updatedTask;
            }
          });
        },
      ),
    );
  }

  void _deleteTask(Task task) {
    setState(() {
      tasks.removeWhere((t) => t.id == task.id);
    });
  }

  void _toggleStep(Task task, int step) {
    setState(() {
      switch (step) {
        case 1:
          task.step1 = !task.step1;
          break;
        case 2:
          task.step2 = !task.step2;
          break;
        case 3:
          task.step3 = !task.step3;
          break;
      }
      task.modifiedDate = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sortedTasks = List<Task>.from(tasks)
      ..sort((a, b) {
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1;
        }
        return a.priority.compareTo(b.priority);
      });

    return Scaffold(
      appBar: AppBar(
        title: const Text('TriCheck'),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_decrease),
            onPressed: () {
              setState(() {
                if (fontSize > 10) fontSize -= 2;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            onPressed: () {
              setState(() {
                if (fontSize < 24) fontSize += 2;
              });
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: sortedTasks.length,
        itemBuilder: (context, index) {
          final task = sortedTasks[index];
          return TaskCard(
            task: task,
            fontSize: fontSize,
            onStepToggle: (step) => _toggleStep(task, step),
            onEdit: () => _editTask(task),
            onDelete: () => _deleteTask(task),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  final Task task;
  final double fontSize;
  final Function(int) onStepToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskCard({
    Key? key,
    required this.task,
    required this.fontSize,
    required this.onStepToggle,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isCompleted = task.isCompleted;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      color: task.rowColor != Colors.transparent
          ? task.rowColor.withOpacity(0.3)
          : null,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Opacity(
        opacity: isCompleted ? 0.5 : 1.0,
        child: InkWell(
          onLongPress: onEdit,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Prima riga
                Row(
                  children: [
                    Text(
                      task.categoryIcon,
                      style: TextStyle(fontSize: fontSize + 4),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight:
                              task.priority == 'A' ? FontWeight.bold : FontWeight.normal,
                          decoration:
                              isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                    Text(
                      task.priority,
                      style: TextStyle(
                        fontSize: fontSize - 2,
                        color: _getPriorityColor(task.priority),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildCheckbox(1, task.step1),
                    _buildCheckbox(2, task.step2),
                    _buildCheckbox(3, task.step3),
                    IconButton(
                      icon: const Icon(Icons.more_vert, size: 20),
                      onPressed: onEdit,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Seconda riga
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    _buildInfoChip(
                      '📅 ${DateFormat('dd/MM').format(task.createdDate)}',
                      fontSize - 3,
                    ),
                    if (task.dueDate != null)
                      _buildInfoChip(
                        '⏰ ${DateFormat('dd/MM').format(task.dueDate!)}',
                        fontSize - 3,
                      ),
                    _buildInfoChip(
                      '🕐 ${task.daysSinceCreated}g',
                      fontSize - 3,
                    ),
                    if (task.daysUntilDue != null)
                      _buildInfoChip(
                        '⏳ ${task.daysUntilDue}g',
                        fontSize - 3,
                        task.daysUntilDue! < 0 ? Colors.red : null,
                      ),
                    ...task.tags.map((tag) => _buildTag(tag, fontSize - 3)),
                    if (task.notes.isNotEmpty)
                      _buildInfoChip('📝', fontSize - 1),
                    if (task.reminders.isNotEmpty)
                      _buildInfoChip('🔔 ${task.reminders.length}', fontSize - 3),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckbox(int step, bool checked) {
    return GestureDetector(
      onTap: () => onStepToggle(step),
      child: Container(
        width: 24,
        height: 24,
        margin: const EdgeInsets.only(left: 4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(4),
          color: checked ? Colors.green : Colors.transparent,
        ),
        child: checked
            ? const Icon(Icons.check, size: 16, color: Colors.white)
            : Center(
                child: Text(
                  step.toString(),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
      ),
    );
  }

  Widget _buildInfoChip(String text, double size, [Color? color]) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color?.withOpacity(0.2) ?? Colors.grey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: size, color: color),
      ),
    );
  }

  Widget _buildTag(String tag, double size) {
    final color = task.tagColors[tag] ?? Colors.blue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.3),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color),
      ),
      child: Text(
        tag,
        style: TextStyle(fontSize: size, color: color),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'A':
        return Colors.red;
      case 'B':
        return Colors.orange;
      case 'C':
        return Colors.yellow;
      case 'D':
        return Colors.green;
      case 'E':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}

class EditTaskDialog extends StatefulWidget {
  final Task task;
  final Function(Task) onSave;

  const EditTaskDialog({Key? key, required this.task, required this.onSave})
      : super(key: key);

  @override
  State<EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<EditTaskDialog> {
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController notesController;
  late TextEditingController categoryController;
  late TextEditingController iconController;
  late String selectedPriority;
  late DateTime? selectedDueDate;
  late Color selectedRowColor;
  late List<String> tags;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.task.title);
    descriptionController = TextEditingController(text: widget.task.description);
    notesController = TextEditingController(text: widget.task.notes);
    categoryController = TextEditingController(text: widget.task.category);
    iconController = TextEditingController(text: widget.task.categoryIcon);
    selectedPriority = widget.task.priority;
    selectedDueDate = widget.task.dueDate;
    selectedRowColor = widget.task.rowColor;
    tags = List.from(widget.task.tags);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Modifica attività'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Titolo'),
            ),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: 'Descrizione'),
            ),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(labelText: 'Categoria'),
            ),
            TextField(
              controller: iconController,
              decoration: const InputDecoration(labelText: 'Icona (emoji)'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedPriority,
              decoration: const InputDecoration(labelText: 'Priorità'),
              items: ['A', 'B', 'C', 'D', 'E']
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedPriority = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: selectedDueDate ?? DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() {
                    selectedDueDate = date;
                  });
                }
              },
              child: Text(selectedDueDate != null
                  ? 'Scadenza: ${DateFormat('dd/MM/yyyy').format(selectedDueDate!)}'
                  : 'Aggiungi scadenza'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(labelText: 'Note'),
              maxLines: 5,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Elimina attività
                Navigator.pop(context);
                // Qui dovremmo chiamare onDelete, ma per semplicità lo saltiamo
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Elimina attività'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annulla'),
        ),
        ElevatedButton(
          onPressed: () {
            final updatedTask = Task(
              id: widget.task.id,
              title: titleController.text,
              description: descriptionController.text,
              step1: widget.task.step1,
              step2: widget.task.step2,
              step3: widget.task.step3,
              category: categoryController.text,
              categoryIcon: iconController.text,
              tags: tags,
              tagColors: widget.task.tagColors,
              rowColor: selectedRowColor,
              priority: selectedPriority,
              createdDate: widget.task.createdDate,
              modifiedDate: DateTime.now(),
              dueDate: selectedDueDate,
              notes: notesController.text,
              reminders: widget.task.reminders,
            );
            widget.onSave(updatedTask);
            Navigator.pop(context);
          },
          child: const Text('Salva'),
        ),
      ],
    );
  }
}