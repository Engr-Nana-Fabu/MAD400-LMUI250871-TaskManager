import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
  });

  Color _priorityColor() {
    switch (task.priority) {
      case 'High':
        return Colors.red;
      case 'Medium':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  IconData _categoryIcon() {
    switch (task.category) {
      case 'School':
        return Icons.school;
      case 'Personal':
        return Icons.person;
      case 'Health':
        return Icons.favorite;
      default:
        return Icons.task;
    }
  }

  bool _isOverdue() {
    final today = DateTime.now();
    final dueDate = DateTime(
      task.dueDate.year,
      task.dueDate.month,
      task.dueDate.day,
    );
    final currentDate = DateTime(today.year, today.month, today.day);

    return dueDate.isBefore(currentDate) && !task.isCompleted;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: _isOverdue() ? Colors.red.shade50 : Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: _isOverdue()
            ? const BorderSide(color: Colors.red, width: 1.2)
            : BorderSide.none,
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: _priorityColor().withOpacity(0.15),
          child: Icon(
            _categoryIcon(),
            color: _priorityColor(),
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: task.isCompleted ? Colors.grey : Colors.black,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            '${task.category} • ${task.priority} • Due: ${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}',
          ),
        ),
        trailing: Icon(
          task.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
          color: task.isCompleted ? Colors.green : Colors.grey,
        ),
      ),
    );
  }
}