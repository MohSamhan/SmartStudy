import 'package:material_ui/material_ui.dart';
import 'database_helper.dart';

class AssignmentManagementScreen extends StatefulWidget {
  const AssignmentManagementScreen({super.key});

  @override
  State<AssignmentManagementScreen> createState() =>
      _AssignmentManagementScreenState();
}

class _AssignmentManagementScreenState
    extends State<AssignmentManagementScreen> {

  // Store assignments
  final List<Map<String, dynamic>> assignments = [];
  // Store subjects loaded from SQLite
List<Map<String, dynamic>> subjects = [];

// Load subjects from SQLite
Future<void> loadSubjects() async {
  final savedSubjects =
      await DatabaseHelper.instance.getSubjects();

  if (!mounted) return;

  setState(() {
    subjects = savedSubjects;
  });
}

// Load assignments from SQLite
Future<void> loadAssignments() async {
  final data = await DatabaseHelper.instance.getAssignments();

  if (!mounted) return;

  setState(() {
    assignments.clear();

    for (var assignment in data) {
      assignments.add({
        'id': assignment['id'],
        'title': assignment['title'],
        'subject': assignment['subject'],
        'description': assignment['description'],
        'dueDate': DateTime.parse(assignment['dueDate']),
        'status': assignment['status'],
      });
    }
  });
}

@override
void initState() {
  super.initState();

  loadAssignments();
  loadSubjects();
}

  // Assignment form controllers
  final TextEditingController titleController =
      TextEditingController();

  final TextEditingController descriptionController =
      TextEditingController();

  // Add a new assignment
  void showAddAssignmentDialog() {
    titleController.clear();
    descriptionController.clear();

    String? dialogSubject =
        subjects.isNotEmpty ? subjects[0]['name'] : null;

    DateTime? dialogDueDate;
    String dialogStatus = 'Pending';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Add Assignment'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Assignment title
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Assignment Title',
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
                        child: Text(subject['name']),
                      );
                    }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          dialogSubject = value;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // Assignment description
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Due date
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
                            dialogDueDate = pickedDate;
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        dialogDueDate == null
                            ? 'Select Due Date'
                            : '${dialogDueDate!.day}/${dialogDueDate!.month}/${dialogDueDate!.year}',
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Assignment status
                    DropdownButtonFormField<String>(
                      initialValue: dialogStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Pending', 'Completed'].map((status) {
                        return DropdownMenuItem<String>(
                          value: status,
                          child: Text(status),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            dialogStatus = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),

              // Dialog buttons
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),

                
ElevatedButton(
  onPressed: () async {
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();

    // Validate assignment details
    if (title.isEmpty ||
        description.isEmpty ||
        dialogSubject == null ||
        dialogDueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields'),
        ),
      );
      return;
    }

    // Prepare assignment details
    final newAssignment = {
      'title': title,
      'subject': dialogSubject,
      'description': description,
      'dueDate': dialogDueDate!.toIso8601String(),
      'status': dialogStatus,
    };

    // Save assignment in SQLite
    await DatabaseHelper.instance.insertAssignment(
      newAssignment,
    );

    if (!mounted || !dialogContext.mounted) return;

    // Reload assignments from SQLite
    await loadAssignments();

    if (!mounted || !dialogContext.mounted) return;

    Navigator.pop(dialogContext);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Assignment saved successfully'),
      ),
    );
  },
  child: const Text('Save Assignment'),
),

              ],
            );
          },
        );
      },
    );
  }

  // Edit an existing assignment
  void editAssignment(int index) {
    final assignment = assignments[index];

    titleController.text = assignment['title'];
    descriptionController.text = assignment['description'];

    String? dialogSubject = assignment['subject'];
    DateTime dialogDueDate = assignment['dueDate'];
    String dialogStatus = assignment['status'];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Assignment'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Assignment title
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Assignment Title',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Subject selection
                    DropdownButtonFormField<String>(
                      initialValue: dialogSubject,
                      decoration: const InputDecoration(
                        labelText: 'Subject',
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

                    // Description
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Due date
                    OutlinedButton.icon(
                      onPressed: () async {
                        final pickedDate = await showDatePicker(
                          context: dialogContext,
                          initialDate: dialogDueDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );

                        if (pickedDate != null) {
                          setDialogState(() {
                            dialogDueDate = pickedDate;
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        '${dialogDueDate.day}/${dialogDueDate.month}/${dialogDueDate.year}',
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Assignment status
                    DropdownButtonFormField<String>(
                      initialValue: dialogStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Pending', 'Completed'].map((status) {
                        return DropdownMenuItem<String>(
                          value: status,
                          child: Text(status),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            dialogStatus = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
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
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();

    // Validate assignment details
    if (title.isEmpty ||
        description.isEmpty ||
        dialogSubject == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields'),
        ),
      );
      return;
    }

    // Updated assignment details
    final updatedAssignment = {
      'title': title,
      'subject': dialogSubject,
      'description': description,
      'dueDate': dialogDueDate.toIso8601String(),
      'status': dialogStatus,
    };

    // Update assignment in SQLite
    await DatabaseHelper.instance.updateAssignment(
      assignment['id'],
      updatedAssignment,
    );

    if (!mounted || !dialogContext.mounted) return;

    await loadAssignments();

    if (!mounted || !dialogContext.mounted) return;

    Navigator.pop(dialogContext);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Assignment updated successfully'),
      ),
    );
  },
  child: const Text('Update Assignment'),
),
              ],
            );
          },
        );
      },
    );
  }

 // Delete an assignment
void deleteAssignment(int index) {
  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Delete Assignment'),
        content: const Text(
          'Are you sure you want to delete this assignment?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final id = assignments[index]['id'];

              await DatabaseHelper.instance.deleteAssignment(id);

              if (!mounted) return;

              await loadAssignments();

              if (!mounted || !dialogContext.mounted) return;

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                  content: Text('Assignment deleted successfully'),
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );
}

  // Dispose controllers
  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // Assignment management screen
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Assignment Management',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
      ),

      // Display assignment cards
      body: assignments.isEmpty
          ? const Center(
              child: Text('No assignments added yet'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: assignments.length,
              itemBuilder: (context, index) {
                final assignment = assignments[index];
                final DateTime dueDate = assignment['dueDate'];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      assignment['title'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 6),
                        Text('Subject: ${assignment['subject']}'),
                        Text(
                          'Description: ${assignment['description']}',
                        ),
                        Text(
                          'Due Date: ${dueDate.day}/${dueDate.month}/${dueDate.year}',
                        ),
                        Text('Status: ${assignment['status']}'),
                      ],
                    ),

                    // Edit and Delete buttons
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.blue,
                          ),
                          onPressed: () {
                            editAssignment(index);
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            deleteAssignment(index);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

      // Add assignment button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showAddAssignmentDialog,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Assignment'),
      ),
    );
  }
}
