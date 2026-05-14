import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_card.dart';
import 'profile_screen.dart';
import 'task_detail_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final List<Task> _tasks = [
    Task(
      title: 'Complete Flutter assignment',
      description: 'Build the personal task manager app and prepare for defence.',
      category: 'School',
      priority: 'High',
      dueDate: DateTime.now().add(const Duration(days: 3)),
    ),
    Task(
      title: 'Morning exercise',
      description: 'Do at least 20 minutes of physical exercise.',
      category: 'Health',
      priority: 'Medium',
      dueDate: DateTime.now().add(const Duration(days: 1)),
    ),
  ];

  int _selectedTabIndex = 0;
  String _selectedFilter = 'All';
  String _searchQuery = '';
  bool _isSearching = false;

  final List<String> _categories = ['School', 'Personal', 'Health'];
  final List<String> _priorities = ['Low', 'Medium', 'High'];

  List<Task> get _filteredTasks {
    List<Task> filtered = List.from(_tasks);

    if (_selectedFilter == 'Pending') {
      filtered = filtered.where((task) => !task.isCompleted).toList();
    } else if (_selectedFilter == 'Completed') {
      filtered = filtered.where((task) => task.isCompleted).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
            (task) =>
            task.title.toLowerCase().contains(_searchQuery.toLowerCase()),
      )
          .toList();
    }

    return filtered;
  }

  int get _completedCount {
    return _tasks.where((task) => task.isCompleted).length;
  }

  int get _pendingCount {
    return _tasks.where((task) => !task.isCompleted).length;
  }

  double get _completionProgress {
    if (_tasks.isEmpty) {
      return 0;
    }
    return _completedCount / _tasks.length;
  }

  void _addTask(Task task) {
    setState(() {
      _tasks.add(task);
    });
  }

  void _updateTask(int index, Task updatedTask) {
    setState(() {
      _tasks[index] = updatedTask;
    });
  }

  void _deleteTask(Task task) {
    setState(() {
      _tasks.remove(task);
    });
  }

  void _toggleTaskCompletion(Task task) {
    setState(() {
      task.isCompleted = !task.isCompleted;
    });
  }

  void _clearAllTasks() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear All Tasks'),
          content: const Text('Are you sure you want to delete all tasks?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _tasks.clear();
                });
                Navigator.pop(dialogContext);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Clear All'),
            ),
          ],
        );
      },
    );
  }

  void _sortTasksByDueDate() {
    setState(() {
      _tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    });
  }

  void _sortTasksByPriority() {
    final Map<String, int> priorityRank = {
      'High': 1,
      'Medium': 2,
      'Low': 3,
    };

    setState(() {
      _tasks.sort(
            (a, b) => priorityRank[a.priority]!.compareTo(
          priorityRank[b.priority]!,
        ),
      );
    });
  }

  void _openTaskDetail(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return TaskDetailScreen(
            task: task,
            onToggleComplete: () => _toggleTaskCompletion(task),
            onDelete: () => _deleteTask(task),
            onEdit: () => _showTaskBottomSheet(existingTask: task),
          );
        },
      ),
    );
  }

  void _showTaskBottomSheet({Task? existingTask}) {
    final bool isEditing = existingTask != null;

    final TextEditingController titleController = TextEditingController(
      text: existingTask?.title ?? '',
    );
    final TextEditingController descriptionController = TextEditingController(
      text: existingTask?.description ?? '',
    );

    String selectedCategory = existingTask?.category ?? _categories.first;
    String selectedPriority = existingTask?.priority ?? _priorities.first;
    DateTime? selectedDueDate = existingTask?.dueDate;

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (context, setBottomSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isEditing ? 'Edit Task' : 'Add New Task',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Task Title',
                          prefixIcon: Icon(Icons.title),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter task title';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          prefixIcon: Icon(Icons.description),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter task description';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        value: selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category),
                        ),
                        items: _categories.map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setBottomSheetState(() {
                            selectedCategory = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        value: selectedPriority,
                        decoration: const InputDecoration(
                          labelText: 'Priority',
                          prefixIcon: Icon(Icons.flag),
                        ),
                        items: _priorities.map((priority) {
                          return DropdownMenuItem(
                            value: priority,
                            child: Text(priority),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setBottomSheetState(() {
                            selectedPriority = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade500),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                selectedDueDate == null
                                    ? 'No due date selected'
                                    : 'Due Date: ${selectedDueDate!.day}/${selectedDueDate!.month}/${selectedDueDate!.year}',
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                final DateTime? pickedDate =
                                await showDatePicker(
                                  context: context,
                                  initialDate:
                                  selectedDueDate ?? DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2035),
                                );

                                if (pickedDate != null) {
                                  setBottomSheetState(() {
                                    selectedDueDate = pickedDate;
                                  });
                                }
                              },
                              child: const Text('Pick Date'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: Icon(isEditing ? Icons.save : Icons.add),
                          label: Text(isEditing ? 'Save Changes' : 'Add Task'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              if (selectedDueDate == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Please select a due date'),
                                  ),
                                );
                                return;
                              }

                              final Task newTask = Task(
                                title: titleController.text.trim(),
                                description:
                                descriptionController.text.trim(),
                                category: selectedCategory,
                                priority: selectedPriority,
                                dueDate: selectedDueDate!,
                                isCompleted:
                                existingTask?.isCompleted ?? false,
                              );

                              if (isEditing) {
                                final int index = _tasks.indexOf(existingTask);
                                _updateTask(index, newTask);
                              } else {
                                _addTask(newTask);
                              }

                              Navigator.pop(bottomSheetContext);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  PreferredSizeWidget _buildTaskAppBar() {
    return AppBar(
      title: _isSearching
          ? TextField(
        autofocus: true,
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
          hintText: 'Search by title...',
          hintStyle: TextStyle(color: Colors.white70),
          border: InputBorder.none,
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
      )
          : const Text('My Tasks'),
      actions: [
        IconButton(
          icon: Icon(_isSearching ? Icons.close : Icons.search),
          onPressed: () {
            setState(() {
              _isSearching = !_isSearching;

              if (!_isSearching) {
                _searchQuery = '';
              }
            });
          },
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.sort),
          onSelected: (value) {
            if (value == 'Due Date') {
              _sortTasksByDueDate();
            } else {
              _sortTasksByPriority();
            }
          },
          itemBuilder: (context) {
            return const [
              PopupMenuItem(
                value: 'Due Date',
                child: Text('Sort by Due Date'),
              ),
              PopupMenuItem(
                value: 'Priority',
                child: Text('Sort by Priority'),
              ),
            ];
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete_sweep),
          onPressed: _tasks.isEmpty ? null : _clearAllTasks,
        ),
      ],
    );
  }

  Widget _buildStatisticsBar() {
    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statItem('Total', _tasks.length.toString()),
                _statItem('Completed', _completedCount.toString()),
                _statItem('Pending', _pendingCount.toString()),
              ],
            ),
            const SizedBox(height: 14),
            LinearProgressIndicator(
              value: _completionProgress,
              minHeight: 9,
              borderRadius: BorderRadius.circular(20),
              backgroundColor: Colors.grey.shade300,
              color: Colors.red,
            ),
            const SizedBox(height: 8),
            Text(
              '${(_completionProgress * 100).toStringAsFixed(0)}% completed',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        Text(label),
      ],
    );
  }

  Widget _buildFilterButtons() {
    final List<String> filters = ['All', 'Pending', 'Completed'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: filters.map((filter) {
          final bool isSelected = _selectedFilter == filter;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                selected: isSelected,
                label: Center(child: Text(filter)),
                selectedColor: Colors.red,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedFilter = filter;
                  });
                },
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTaskListBody() {
    final List<Task> visibleTasks = _filteredTasks;

    return Column(
      children: [
        _buildStatisticsBar(),
        _buildFilterButtons(),
        const SizedBox(height: 8),
        Expanded(
          child: visibleTasks.isEmpty
              ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                _tasks.isEmpty
                    ? 'No tasks yet. Tap the + button to add your first task.'
                    : 'No tasks match your current filter or search.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          )
              : ListView.builder(
            itemCount: visibleTasks.length,
            itemBuilder: (context, index) {
              final Task task = visibleTasks[index];

              return Dismissible(
                key: ValueKey(task),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                onDismissed: (_) {
                  _deleteTask(task);
                },
                child: TaskCard(
                  task: task,
                  onTap: () => _openTaskDetail(task),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      Scaffold(
        appBar: _buildTaskAppBar(),
        body: _buildTaskListBody(),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showTaskBottomSheet(),
          child: const Icon(Icons.add),
        ),
      ),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedTabIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTabIndex,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _selectedTabIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.task_alt),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}