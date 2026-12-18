
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'database_helper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? profileImage;
  final ImagePicker imagePicker = ImagePicker();

  final fullNameController = TextEditingController();
  final studentIdController = TextEditingController();
  final emailController = TextEditingController();
  final contactController = TextEditingController();
  final courseController = TextEditingController();
  final universityController = TextEditingController();

  bool isSaved = false;
  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
    loadProfileImage();
  }
void testProfileValidation() {
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Test Profile Validation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
              ),
            ),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(
                labelText: 'Mobile Number',
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              final email = emailController.text.trim();
              final phone = phoneController.text.trim();

              final emailPattern =
                  RegExp(r'^[\w.-]+@[\w.-]+\.[A-Za-z]{2,}$');

              final phonePattern =
                  RegExp(r'^(?:\+94|0)7[0-9]{8}$');

              String message;

              if (!emailPattern.hasMatch(email)) {
                message = 'Invalid email address';
              } else if (!phonePattern.hasMatch(phone)) {
                message = 'Invalid mobile number';
              } else {
                message = 'Email and mobile number are valid!';
              }

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(message)),
              );

              Navigator.pop(dialogContext);
            },
            child: const Text('Test'),
          ),
        ],
      );
    },
  ).then((_) {
    emailController.dispose();
    phoneController.dispose();
  });
}
  // Load saved student details from SQLite
  Future<void> loadProfile() async {
    final profile = await DatabaseHelper.instance.getProfile();

    if (profile != null && mounted) {
      setState(() {
        fullNameController.text = profile['fullName'];
        studentIdController.text = profile['studentId'];
        emailController.text = profile['email'];
        contactController.text = profile['contactNumber'];
        courseController.text = profile['course'];
        universityController.text = profile['university'];
        isSaved = true;
      });
    }
  }
Future<void> cancelEdit() async {
  await loadProfile();

  if (!mounted) return;

  setState(() {
    isEditing = false;
  });
}
  // Save student details to SQLite
Future<void> saveProfile() async {
  if (fullNameController.text.trim().isEmpty ||
      studentIdController.text.trim().isEmpty ||
      emailController.text.trim().isEmpty ||
      contactController.text.trim().isEmpty ||
      courseController.text.trim().isEmpty ||
      universityController.text.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please fill in all fields')),
    );
    return;
  }

  final email = emailController.text.trim();
  final emailPattern = RegExp(r'^[\w.-]+@[\w.-]+\.[A-Za-z]{2,}$');

  if (!emailPattern.hasMatch(email)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please enter a valid email address')),
    );
    return;
  }

  final contact = contactController.text.trim();
  final contactPattern = RegExp(r'^(?:\+94|0)7[0-9]{8}$');

  if (!contactPattern.hasMatch(contact)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Enter a valid mobile number (07XXXXXXXX or +947XXXXXXXX)'),
      ),
    );
    return;
  }

  await DatabaseHelper.instance.saveProfile({
    'id': 1,
    'fullName': fullNameController.text.trim(),
    'studentId': studentIdController.text.trim(),
    'email': email,
    'contactNumber': contact,
    'course': courseController.text.trim(),
    'university': universityController.text.trim(),
  });

  if (!mounted) return;

  setState(() {
    isSaved = true;
    isEditing = false;
  });

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Profile updated successfully')),
  );
}


  // Load saved profile picture
  Future<void> loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final imagePath = prefs.getString('profileImage');

    if (imagePath != null && File(imagePath).existsSync() && mounted) {
      setState(() {
        profileImage = File(imagePath);
      });
    }
  }

  // Select profile picture
  Future<void> selectProfileImage() async {
    final XFile? image = await imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profileImage', image.path);

    if (!mounted) return;

    setState(() {
      profileImage = File(image.path);
    });
  }

  Widget profileField(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        readOnly: isSaved && !isEditing,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    fullNameController.dispose();
    studentIdController.dispose();
    emailController.dispose();
    contactController.dispose();
    courseController.dispose();
    universityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),

          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 55,
                  backgroundImage: profileImage != null
                      ? FileImage(profileImage!)
                      : null,
                  child: profileImage == null
                      ? const Icon(Icons.person, size: 55)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: IconButton(
                    onPressed: selectProfileImage,
                    icon: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          Center(
            child: Text(
              isSaved ? fullNameController.text : 'Student',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Center(child: Text('SmartStudy User')),

          const SizedBox(height: 30),

          const Text(
            'Student Information',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 15),

          profileField('Full Name', fullNameController, Icons.person),
          profileField('Student ID', studentIdController, Icons.badge),
          profileField('Email', emailController, Icons.email),
          profileField('Contact Number', contactController, Icons.phone),
          profileField('Course', courseController, Icons.school),
          profileField('University', universityController, Icons.account_balance),

          if (!isSaved || isEditing) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: saveProfile,
                icon: const Icon(Icons.save),
                label: Text(isEditing ? 'Save Changes' : 'Save Profile'),
              ),
            ),

            if (isEditing)
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: cancelEdit,
                  child: const Text('Cancel'),
                ),
              ),
          ] else ...[
            const Center(
              child: Text(
                'Profile details saved',
                style: TextStyle(color: Colors.green),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    isEditing = true;
                  });
                },
                icon: const Icon(Icons.edit),
                label: const Text('Edit Profile'),
              ),
            ),
          ],

          const SizedBox(height: 25),

          const Text(
            'About',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Application'),
              subtitle: Text('SmartStudy – Student Study Planner'),
            ),
          ),

          const Card(
            child: ListTile(
              leading: Icon(Icons.phone_android),
              title: Text('Version'),
              subtitle: Text('1.0.0'),
            ),
          ),
        ],
      ),
    );
  }
}
