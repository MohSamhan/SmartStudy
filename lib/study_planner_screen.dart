import 'package:material_ui/material_ui.dart';
import 'database_helper.dart';
import 'firestore_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';

class StudyPlannerScreen extends StatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  State<StudyPlannerScreen> createState() =>
      _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen> {
  // Store study tasks
  final List<Map<String, dynamic>> studyTasks = [];
  // Store subjects loaded from SQLite
List<Map<String, dynamic>> subjects = [];
    // Firestore service
  final FirestoreService firestoreService = FirestoreService();
  // Monitor internet connection
final Connectivity connectivity = Connectivity();
StreamSubscription<List<ConnectivityResult>>? connectivitySubscription;
  // Store selected task details
  final TextEditingController titleController =
      TextEditingController();

  String? selectedSubject;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  int selectedDuration = 60;

// Convert saved time into TimeOfDay
TimeOfDay parseTaskTime(String time) {
  final parts = time.split(' ');
  final timeParts = parts[0].split(':');

  int hour = int.parse(timeParts[0]);
  int minute = int.parse(timeParts[1]);

  if (parts.length > 1) {
    final period = parts[1].toUpperCase();

    if (period == 'PM' && hour != 12) {
      hour += 12;
    } else if (period == 'AM' && hour == 12) {
      hour = 0;
    }
  }

  return TimeOfDay(hour: hour, minute: minute);
}

// Synchronize pending study tasks with Firestore
Future<void> syncPendingTasks() async {
  try {
    final pendingDeletions =
        await DatabaseHelper.instance.getPendingDeletions();
    for (var task in pendingDeletions) {
      await firestoreService.deleteTask(task['id'].toString(),);
      await DatabaseHelper.instance.removeTask(task['id']);
      debugPrint('Task deletion synchronized: ${task['id']}');
    }

    // Synchronize pending additions and updates
    final pendingTasks = await DatabaseHelper.instance.getPendingTasks();

    for (var task in pendingTasks) {
      if (task['isDeleted'] == 1) continue;
      await firestoreService.addTask(task['id'].toString(),
        {
          'title': task['title'],
          'subject': task['subject'],
          'date': task['date'],
          'time': task['time'],
          'duration': task['duration'],
          'isCompleted': task['isCompleted'] == 1,
        },);

      await DatabaseHelper.instance.updateTask(task['id'],
        {
          'syncStatus': 1,
        },
      );
      debugPrint('Task synchronized: ${task['id']}');
    }
  } catch (e) {
    debugPrint('Synchronization failed: $e');
  }
}

// Load study tasks from SQLite
Future<void> loadStudyTasks() async {
  final savedTasks = await DatabaseHelper.instance.getTasks();

  if (!mounted) return;

  setState(() {
    studyTasks.clear();

    for (var task in savedTasks) {
      studyTasks.add({
        'id': task['id'],
        'title': task['title'],
        'subject': task['subject'],
        'date': DateTime.parse(task['date']),
        'time': parseTaskTime(task['time']),
        'duration': task['duration'],
        'isCompleted': task['isCompleted'] == 1,
      });
    }
  });
}
// Load subjects from SQLite
Future<void> loadSubjects() async {
  final savedSubjects =
      await DatabaseHelper.instance.getSubjects();

  if (!mounted) return;

  setState(() {
    subjects = savedSubjects;
  });
}

@override
void initState() {
  super.initState();

  loadStudyTasks();
  loadSubjects();

  // Listen for internet connection changes
  connectivitySubscription =
      connectivity.onConnectivityChanged.listen((results) {
    if (results.contains(ConnectivityResult.mobile) ||
        results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet)) {
      debugPrint('Internet connection detected');
      syncPendingTasks();
    }
  });
}

  // Add a new study task
  void showAddTaskDialog() {
    titleController.clear();
    String? dialogSubject = subjects.isNotEmpty ? subjects[0]['name'] : null;
    DateTime? dialogDate;
    TimeOfDay? dialogTime;
    int dialogDuration = 60;

    showDialog(
      context: context, builder: (dialogContext) {
        return StatefulBuilder(builder: (dialogContext, setDialogState) {
            return AlertDialog(title: const Text('Add Study Task'),
              content: SingleChildScrollView(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [TextField(controller: titleController,
                      decoration: const InputDecoration(labelText: 'Task Title',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Subject selection
                    DropdownButtonFormField<String>(
                      initialValue: dialogSubject,
                      decoration: const InputDecoration(
                        labelText: 'Select Subject',
                        border: OutlineInputBorder(),
                      ),
                      items: subjects.map((subject) {
                        return DropdownMenuItem<String>(
                          value: subject['name'],
                          child: Text(subject['name']!),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          dialogSubject = value;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // Study date
                    OutlinedButton.icon(
                      onPressed: () async {
                        final pickedDate = await showDatePicker(
                          context: dialogContext,
                          initialDate: DateTime.now().add(
                            const Duration(days: 1),
                          ),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2030),
                        );

                        if (pickedDate != null) {
                          setDialogState(() {
                            dialogDate = pickedDate;
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        dialogDate == null
                            ? 'Select Study Date'
                            : '${dialogDate!.day}/${dialogDate!.month}/${dialogDate!.year}',
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Study duration
                    DropdownButtonFormField<int>(
                      initialValue: dialogDuration,
                      decoration: const InputDecoration(
                        labelText: 'Study Duration',
                        border: OutlineInputBorder(),
                      ),
                      items: [30, 45, 60, 90, 120].map((minutes) {
                        return DropdownMenuItem<int>(
                          value: minutes,
                          child: Text('$minutes minutes'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            dialogDuration = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),

                    // Study time
                    OutlinedButton.icon(
                      onPressed: () async {
                        final pickedTime = await showTimePicker(
                          context: dialogContext,
                          initialTime: TimeOfDay.now(),
                        );

                        if (pickedTime != null) {
                          setDialogState(() {
                            dialogTime = pickedTime;
                          });
                        }
                      },
                      icon: const Icon(Icons.access_time),
                      label: Text(
                        dialogTime == null
                            ? 'Select Study Time'
                            : dialogTime!.format(dialogContext),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
  TextButton(
    onPressed: () async {
      Navigator.pop(dialogContext);
    },
    child: const Text('Cancel'),
  ),

  ElevatedButton(
   onPressed: () async {
      String taskTitle = titleController.text.trim();

      // Validate task title
      if (taskTitle.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a task title'),
          ),
        );
        return;
      }

      // Validate subject
      if (dialogSubject == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a subject'),
          ),
        );
        return;
      }

      // Validate date and time
      if (dialogDate == null || dialogTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select study date and time'),
          ),
        );
        return;
      }

// Create a new study task
final newTask = {
  'title': taskTitle,
  'subject': dialogSubject!,
  'date': dialogDate!.toIso8601String(),
  'time': dialogTime!.format(context),
  'duration': dialogDuration,
  'isCompleted': 0,
  'syncStatus': 0,
};

final taskId = await DatabaseHelper.instance.insertTask(newTask);

if (!mounted) return;

// Display the task immediately from local storage
setState(() {
  studyTasks.add({
    'id': taskId,
    'title': taskTitle,
    'subject': dialogSubject,
    'date': dialogDate,
    'time': dialogTime,
    'duration': dialogDuration,
    'isCompleted': false,
  });
});

// Close the dialog immediately after saving locally
if (!dialogContext.mounted) return;

Navigator.pop(dialogContext);

ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(
    content: Text('Study task saved locally'),
  ),
);

// Upload the task to Firestore in the background
try {
  await firestoreService.addTask(
    taskId.toString(),
    {
      'title': taskTitle,
      'subject': dialogSubject!,
      'date': dialogDate!.toIso8601String(),
      'time': dialogTime!.format(context),
      'duration': dialogDuration,
      'isCompleted': false,
    },
  );

  await DatabaseHelper.instance.updateTask(
    taskId,
    {
      ...newTask,
      'syncStatus': 1,
    },
  );

  debugPrint('Firestore upload successful: $taskId');
} catch (e) {
  debugPrint('Firestore upload pending: $e');
}
    },
    child: const Text('Save Task'),
  ),
],

            );
          },
        );
      },
    );
  }

// Delete a study task
void deleteStudyTask(int index) {
  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Delete Study Task'),
        content: const Text(
          'Are you sure you want to delete this task?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {

              final taskId = studyTasks[index]['id'];
              // Mark task as deleted in SQLite
              await DatabaseHelper.instance.deleteTask(taskId);
              if (!mounted || !dialogContext.mounted) return;
              // Remove task from the screen
              setState(() {
                studyTasks.removeAt(index);
                
              });

              // Close dialog immediately
              Navigator.pop(dialogContext);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Study task deleted locally'),
                ),
              );

              // Synchronize deletion with Firestore
              try {
                await firestoreService.deleteTask(
                  taskId.toString(),
                );

                // Permanently remove after successful deletion
                await DatabaseHelper.instance.removeTask(taskId);

                debugPrint('Task deletion successful: $taskId');
              } catch (e) {
                debugPrint('Task deletion pending: $e');
              }
            },
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );
}

// Edit an existing study task
void editStudyTask(int index) {
  final task = studyTasks[index];

  titleController.text = task['title'];

  String? dialogSubject = task['subject'];
  DateTime? dialogDate = task['date'];
  TimeOfDay? dialogTime = task['time'];
  int dialogDuration = task['duration'];

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: const Text('Edit Study Task'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Task Title',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    initialValue: dialogSubject,
                    decoration: const InputDecoration(
                      labelText: 'Select Subject',
                      border: OutlineInputBorder(),
                    ),
                    items: subjects.map((subject) {
                      return DropdownMenuItem<String>(
                        value: subject['name'],
                        child: Text(subject['name']!),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        dialogSubject = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  OutlinedButton.icon(
                    onPressed: () async {
                      final pickedDate = await showDatePicker(
                        context: dialogContext,
                        initialDate: dialogDate ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2030),
                      );

                      if (pickedDate != null) {
                        setDialogState(() {
                          dialogDate = pickedDate;
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      dialogDate == null
                          ? 'Select Study Date'
                          : '${dialogDate!.day}/${dialogDate!.month}/${dialogDate!.year}',
                    ),
                  ),

                  const SizedBox(height: 16),

                  OutlinedButton.icon(
                    onPressed: () async {
                      final pickedTime = await showTimePicker(
                        context: dialogContext,
                        initialTime: dialogTime ?? TimeOfDay.now(),
                      );

                      if (pickedTime != null) {
                        setDialogState(() {
                          dialogTime = pickedTime;
                        });
                      }
                    },
                    icon: const Icon(Icons.access_time),
                    label: Text(
                      dialogTime == null
                          ? 'Select Study Time'
                          : dialogTime!.format(dialogContext),
                    ),
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<int>(
                    initialValue: dialogDuration,
                    decoration: const InputDecoration(
                      labelText: 'Study Duration',
                      border: OutlineInputBorder(),
                    ),
                    items: [30, 45, 60, 90, 120].map((minutes) {
                      return DropdownMenuItem<int>(
                        value: minutes,
                        child: Text('$minutes minutes'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          dialogDuration = value;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Cancel'),
              ),

              ElevatedButton(
                onPressed: () async {
                  final taskTitle = titleController.text.trim();

                  if (taskTitle.isEmpty ||
                      dialogSubject == null ||
                      dialogDate == null ||
                      dialogTime == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please complete all fields'),
                      ),
                    );
                    return;
                  }
// Create updated task details
final updatedTask = {
  'title': taskTitle,
  'subject': dialogSubject!,
  'date': dialogDate!.toIso8601String(),
  'time': dialogTime!.format(dialogContext),
  'duration': dialogDuration,
  'isCompleted': task['isCompleted'] ? 1 : 0,
  'syncStatus': 0,
};

// Update SQLite immediately
await DatabaseHelper.instance.updateTask(
  task['id'],
  updatedTask,
);

if (!mounted || !dialogContext.mounted) return;

// Update the screen immediately
setState(() {
  studyTasks[index] = {
    'id': task['id'],
    'title': taskTitle,
    'subject': dialogSubject,
    'date': dialogDate,
    'time': dialogTime,
    'duration': dialogDuration,
    'isCompleted': task['isCompleted'],
  };
});

// Close dialog immediately
Navigator.pop(dialogContext);

ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(
    content: Text('Study task updated locally'),
  ),
);

// Update Firestore in the background
try {
  await firestoreService.updateTask(
    task['id'].toString(),
    {
      'title': taskTitle,
      'subject': dialogSubject!,
      'date': dialogDate!.toIso8601String(),
      'time': dialogTime!.format(dialogContext),
      'duration': dialogDuration,
      'isCompleted': task['isCompleted'],
    },
  );

  await DatabaseHelper.instance.updateTask(
    task['id'],
    {
      ...updatedTask,
      'syncStatus': 1,
    },
  );

  debugPrint('Firestore update successful: ${task['id']}');
} catch (e) {
  debugPrint('Firestore update pending: $e');
}
                },
                child: const Text('Update Task'),
              ),
            ],
          );
        },
      );
    },
  );
}
@override
void dispose() {
  connectivitySubscription?.cancel();
  titleController.dispose();
  super.dispose();
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Study Planner',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Study Tasks',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${studyTasks.length} study tasks available',
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),

            Expanded(
              child: studyTasks.isEmpty
                  ? const Center(
                      child: Text('No study tasks added yet'),
                    )
                  : ListView.builder(
                      itemCount: studyTasks.length,

                      itemBuilder: (context, index) {
  final task = studyTasks[index];

  final DateTime taskDate = task['date'];
  final TimeOfDay taskTime = task['time'];

  return Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      title: Text(
        task['title'],
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          Text('Subject: ${task['subject']}'),
          Text(
            'Date: ${taskDate.day}/${taskDate.month}/${taskDate.year}',
          ),
          Text('Time: ${taskTime.format(context)}'),
          Text('Duration: ${task['duration']} minutes'),
          Text(
            task['isCompleted'] ? 'Completed' : 'Not Completed',
          ),
        ],
      ),
      trailing: Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    IconButton(
      icon: const Icon(
        Icons.edit,
        color: Colors.blue,
      ),
      onPressed: () async {
        editStudyTask(index);
      },
    ),

    Checkbox(
  value: task['isCompleted'],
  onChanged: (value) async {
    final updatedStatus = value ?? false;

    // Update completion status in SQLite
    await DatabaseHelper.instance.updateTask(
      task['id'],
      {
        'title': task['title'],
        'subject': task['subject'],
        'date': (task['date'] as DateTime).toIso8601String(),
        'time':
            '${(task['time'] as TimeOfDay).hour}:${(task['time'] as TimeOfDay).minute}',
        'duration': task['duration'],
        'isCompleted': updatedStatus ? 1 : 0,
      },
    );
    try {
  await FirestoreService().updateTask(
    task['id'].toString(),
    {
      'title': task['title'],
      'subject': task['subject'],
      'date': (task['date'] as DateTime).toIso8601String(),
      'time':
          '${(task['time'] as TimeOfDay).hour}:${(task['time'] as TimeOfDay).minute}',
      'duration': task['duration'],
      'isCompleted': updatedStatus,
    },
  );

  await DatabaseHelper.instance.updateTask(
    task['id'],
    {
      'title': task['title'],
      'subject': task['subject'],
      'date': (task['date'] as DateTime).toIso8601String(),
      'time':
          '${(task['time'] as TimeOfDay).hour}:${(task['time'] as TimeOfDay).minute}',
      'duration': task['duration'],
      'isCompleted': updatedStatus ? 1 : 0,
      'syncStatus': 1,
    },
  );
} catch (e) {
  debugPrint('Task sync failed: $e');
}

    if (!mounted) return;

    setState(() {
      studyTasks[index]['isCompleted'] = updatedStatus;
    });
  },
),
    IconButton(
      icon: const Icon(
        Icons.delete,
        color: Colors.red,
      ),
      onPressed: () async {
        deleteStudyTask(index);
      },
    ),
  ],
),
    ),
  );
},

                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showAddTaskDialog,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Study Task'),
      ),
    );
  }
}
