
import 'package:material_ui/material_ui.dart';
import 'subject_data.dart';
import 'database_helper.dart';

class SubjectManagementScreen extends StatefulWidget {
  const SubjectManagementScreen({super.key});

  @override
  State<SubjectManagementScreen> createState() =>
      _SubjectManagementScreenState();
}

class _SubjectManagementScreenState
    extends State<SubjectManagementScreen> {

  final TextEditingController searchController =
      TextEditingController();

  List<Map<String, dynamic>> subjects = [];

  String searchText = '';
  String selectedFilterCategory = 'All Categories';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadSubjects();
  }

  // Load subjects from SQLite
  Future<void> loadSubjects() async {
    final savedSubjects =
        await DatabaseHelper.instance.getSubjects();

    // Add default subjects only when the table is empty
    if (savedSubjects.isEmpty) {
      final initialSubjects = [
        {
          'name': 'Programming',
          'category': 'Software Development',
        },
        {
          'name': 'Database Management',
          'category': 'Computer Science',
        },
        {
          'name': 'Software Engineering',
          'category': 'Software Development',
        },
      ];

      for (final subject in initialSubjects) {
        await DatabaseHelper.instance.insertSubject(subject);
      }
    }

    final updatedSubjects =
        await DatabaseHelper.instance.getSubjects();

    if (!mounted) return;

    setState(() {
      subjects = updatedSubjects;
      isLoading = false;
    });
  }

  // Search and filter subjects
  List<Map<String, dynamic>> get filteredSubjects {
    return subjects.where((subject) {
      final matchesSearch = subject['name']
          .toString()
          .toLowerCase()
          .contains(searchText.toLowerCase());

      final matchesCategory =
          selectedFilterCategory == 'All Categories' ||
          subject['category'] == selectedFilterCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  // Add a new subject

void showAddSubjectDialog() {
  final nameController = TextEditingController();
  String selectedCategory = subjectCategories[0];

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: const Text('Add New Subject'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Subject Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: subjectCategories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          selectedCategory = value;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final subjectName = nameController.text.trim();

                  if (subjectName.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a subject name'),
                      ),
                    );
                    return;
                  }

                  final alreadyExists = subjects.any(
                    (subject) =>
                        subject['name'].toString().toLowerCase() ==
                        subjectName.toLowerCase(),
                  );

                  if (alreadyExists) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('This subject already exists'),
                      ),
                    );
                    return;
                  }

                  await DatabaseHelper.instance.insertSubject({
                    'name': subjectName,
                    'category': selectedCategory,
                  });

                  await loadSubjects();

                  if (!mounted || !dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Subject added successfully'),
                    ),
                  );
                },
                child: const Text('Add Subject'),
                            ),
            ],
          );
        },
      );
    },
  );
}


  // Edit an existing subject
  
void editSubject(Map<String, dynamic> subject) {
  final nameController = TextEditingController(
    text: subject['name'],
  );

  String selectedCategory = subject['category'];

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: const Text('Edit Subject'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Subject Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: subjectCategories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          selectedCategory = value;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final newName = nameController.text.trim();

                  if (newName.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a subject name'),
                      ),
                    );
                    return;
                  }

                  final alreadyExists = subjects.any(
                    (item) =>
                        item['id'] != subject['id'] &&
                        item['name'].toString().toLowerCase() ==
                            newName.toLowerCase(),
                  );

                  if (alreadyExists) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('This subject already exists'),
                      ),
                    );
                    return;
                  }

                  await DatabaseHelper.instance.updateSubject(
                    subject['id'],
                    {
                      'name': newName,
                      'category': selectedCategory,
                    },
                  );

                  await loadSubjects();

                  if (!mounted || !dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Subject updated successfully'),
                    ),
                  );
                },
                                child: const Text('Update'),
              ),
            ],
          );
        },
      );
    },
  );
}

  // Delete a subject
  Future<void> deleteSubject(Map<String, dynamic> subject) async {
    await DatabaseHelper.instance.deleteSubject(subject['id']);

    await loadSubjects();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Subject deleted successfully'),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Subject Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Subjects',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${subjects.length} subjects available',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Search field
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search subjects...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),

            const SizedBox(height: 16),

            // Category filter
            DropdownButtonFormField<String>(
              initialValue: selectedFilterCategory,
              decoration: InputDecoration(
                labelText: 'Filter by Category',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              items: [
                'All Categories',
                ...subjectCategories,
              ].map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedFilterCategory = value;
                  });
                }
              },
            ),

            const SizedBox(height: 12),

            // Subject list
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredSubjects.isEmpty
                      ? const Center(
                          child: Text('No matching subjects found'),
                        )
                      : ListView.builder(
                          itemCount: filteredSubjects.length,
                          itemBuilder: (context, index) {
                            final subject = filteredSubjects[index];

                            return Card(
                              color: Colors.white,
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFFEFF6FF),
                                  child: Icon(
                                    Icons.menu_book,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                                title: Text(
                                  subject['name'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(subject['category']),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        color: Color(0xFF2563EB),
                                      ),
                                      onPressed: () {
                                        editSubject(subject);
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        deleteSubject(subject);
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
        onPressed: showAddSubjectDialog,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Subject'),
      ),
    );
  }
}
