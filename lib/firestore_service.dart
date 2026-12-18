
import 'package:cloud_firestore/cloud_firestore.dart';

// Handle online study task operations
class FirestoreService {
  final CollectionReference studyTasks =
      FirebaseFirestore.instance.collection('study_tasks');

  Future<void> addTask(String localId,Map<String, dynamic> task,) async {
    await studyTasks.doc(localId).set({
      'title': task['title'],
      'subject': task['subject'],
      'date': task['date'],
      'time': task['time'],
      'duration': task['duration'],
      'isCompleted': task['isCompleted'],
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  
  Future<List<Map<String, dynamic>>> getTasks() async {
    final snapshot = await studyTasks.get();
    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,...doc.data() as Map<String, dynamic>,
      };
    }).toList();
  }

Future<void> updateTask(String localId,Map<String, dynamic> task,) async {
  await studyTasks.doc(localId).set({
    'title': task['title'],
    'subject': task['subject'],
    'date': task['date'],
    'time': task['time'],
    'duration': task['duration'],
    'isCompleted': task['isCompleted'],
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
}

  Future<void> deleteTask(String localId) async {
    await studyTasks.doc(localId).delete();
  }
}
