import 'subject_management_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'assignment_management_screen.dart';
import 'study_planner_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'notes_screen.dart';
import 'profile_screen.dart';
import 'api_test_screen.dart';
import 'widgets/study_summary_card.dart';
import 'database_helper.dart';
import 'welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SmartStudyApp());
}

class SmartStudyApp extends StatelessWidget {
  const SmartStudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartStudy',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
        ),
      ),
      home: Builder(
  builder: (context) {
    return WelcomeScreen(
      onGetStarted: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const DashboardScreen(),
          ),
        );
      },
    );
  },
),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  

  int _selectedIndex = 0;
  int subjectCount = 0;
int assignmentCount = 0;
int completedCount = 0;
double studyHours = 0;
int weeklyGoalMinutes = 600;
int weeklyCompletedMinutes = 0;
double weeklyProgress = 0;

bool isLoading = true;

List<Map<String, dynamic>> upcomingAssignments = [];

String studentName = 'Student';


@override
void initState() {
  super.initState();
  loadDashboardData();
}

Future<void> loadDashboardData() async {

  final profile = await DatabaseHelper.instance.getProfile();
  final savedName = profile?['fullName']?.toString().trim();
  final savedSubjects = await DatabaseHelper.instance.getSubjects();
  final assignments = await DatabaseHelper.instance.getAssignments();
  // Get pending assignments and sort by due date
final pendingAssignments = assignments
    .where((assignment) => assignment['status'] == 'Pending')
    .toList();

pendingAssignments.sort((a, b) {
  return DateTime.parse(a['dueDate'])
      .compareTo(DateTime.parse(b['dueDate']));
});

final upcomingList = pendingAssignments.take(3).toList();

  final tasks = await DatabaseHelper.instance.getTasks();

  final completedTasks =
      tasks.where((task) => task['isCompleted'] == 1).toList();
  
  // Calculate the current week's Monday
final today = DateTime.now();

final weekStart = DateTime(
  today.year,
  today.month,
  today.day,
).subtract(Duration(days: today.weekday - 1));

final weekEnd = weekStart.add(const Duration(days: 7));

// Calculate completed study minutes for this week
weeklyCompletedMinutes = tasks
    .where((task) {
      final taskDate = DateTime.parse(task['date']);

      return task['isCompleted'] == 1 &&
          !taskDate.isBefore(weekStart) &&
          taskDate.isBefore(weekEnd);
    })
    .fold<int>(
      0,
      (total, task) => total + (task['duration'] as int),
    );

// Calculate weekly progress
weeklyProgress =
    (weeklyCompletedMinutes / weeklyGoalMinutes).clamp(0.0, 1.0);

  final totalMinutes = tasks.fold<int>(
    0,
    (total, task) => total + (task['duration'] as int),
  );

  debugPrint('Dashboard assignments: ${assignments.length}');
  debugPrint('Dashboard study tasks: ${tasks.length}');
  debugPrint(
    'Dashboard completed tasks: ${completedTasks.length}',
  );

  if (!mounted) return;

  setState(() {
  subjectCount = savedSubjects.length;
  assignmentCount = assignments.length;
  completedCount = completedTasks.length;
  studyHours = totalMinutes / 60;
  upcomingAssignments = upcomingList;
  isLoading = false;
  studentName =
    savedName == null || savedName.isEmpty
        ? 'Student'
        : savedName;
});

}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'SmartStudy',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: _selectedIndex == 1
    ? const SubjectManagementScreen()
    : _selectedIndex == 2
        ? const StudyPlannerScreen()
        : _selectedIndex == 3
            ? const NotesScreen()
            : _selectedIndex == 4
                ? const ProfileScreen()
                : _selectedIndex == 5
                    ? const AssignmentManagementScreen()
                    : _selectedIndex == 6
                        ? const ApiTestScreen()
                        : SingleChildScrollView(
                        // Keep your existing Dashboard SingleChildScrollView here.
        padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                  'Hello, $studentName!',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),

            const SizedBox(height: 6),

            const Text(
              'Ready to achieve your study goals today?',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Study Overview',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

           Row(
  children: [
    Expanded(
      child: StudySummaryCard(
        title: 'Subjects',
        value: isLoading ? '...' : subjectCount.toString(),
        icon: Icons.menu_book,
        color: Color(0xFF2563EB),
      ),
    ),
    const SizedBox(width: 12),
    Expanded(
      child: StudySummaryCard(
        title: 'Assignments',
        value: isLoading ? '...' : assignmentCount.toString(),
        icon: Icons.assignment,
        color: Color(0xFFF59E0B),
      ),
    ),
  ],
),

const SizedBox(height: 12),

Row(
  children: [
    Expanded(
      child: StudySummaryCard(
        title: 'Completed',
        value: isLoading ? '...' : completedCount.toString(),
        icon: Icons.check_circle,
        color: Color(0xFF16A34A),
      ),
    ),
    const SizedBox(width: 12),
    Expanded(
      child: StudySummaryCard(
        title: 'Study Hours',
        value: isLoading ? '...' : '${studyHours.toStringAsFixed(1)}h',
        icon: Icons.access_time,
        color: Color(0xFF9333EA),
      ),
    ),
  ],
),

            const SizedBox(height: 25),

            const Text(
              'Weekly Progress',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your study goal',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                   LinearProgressIndicator(
                        value: weeklyProgress,
                        minHeight: 10,
                        backgroundColor: Color(0xFFE2E8F0),
                        color: Color(0xFF2563EB),
                        borderRadius: BorderRadius.all(
                          Radius.circular(10),
                        ),
                      ),

                  const SizedBox(height: 10),

                   Text(
                            '${(weeklyProgress * 100).toStringAsFixed(0)}% completed this week',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Upcoming Assignments',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            if (upcomingAssignments.isEmpty)
              const Text(
                'No upcoming assignments',
                style: TextStyle(color: Colors.grey),
              )
            else
              ...upcomingAssignments.map((assignment) {
                final dueDate = DateTime.parse(assignment['dueDate']);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: assignmentCard(
                    assignment['title'],
                    assignment['subject'],
                    '${dueDate.day}/${dueDate.month}/${dueDate.year}',
                  ),
                );
              }),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
      currentIndex: _selectedIndex,

     onTap: (index) {
  setState(() {
    _selectedIndex = index;
  });

  if (index == 0) {
    loadDashboardData();
  }
},

      selectedItemColor: const Color(0xFF2563EB),
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,

      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.menu_book_outlined),
          label: 'Subjects',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_month_outlined),
          label: 'Planner',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.note_alt_outlined),
          label: 'Notes',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
        ),
        BottomNavigationBarItem(
        icon: Icon(Icons.assignment_outlined),
        label: 'Assignments',
        ),
        // Add this item below Assignments
        BottomNavigationBarItem(
          icon: Icon(Icons.api),
          label: 'API Testing',
        ),
      ],
    ),
    );
  }

  Widget summaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget assignmentCard(
    String title,
    String subject,
    String deadline,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.assignment_outlined,
            color: Color(0xFF2563EB),
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subject,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Due: $deadline',
                  style: const TextStyle(
                    color: Color(0xFF2563EB),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
