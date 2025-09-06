import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  Stream<List<Task>> getTasks(String userId) {
    return _firestore
        .collection('tasks')
        .where(Filter.or(
      Filter('ownerId', isEqualTo: userId),
      Filter('sharedWith', arrayContains: userId),
    ))
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Task.fromFirestore(doc)).toList());
  }


  Future<String> createTask(Task task) async {
    final docRef = await _firestore.collection('tasks').add(task.toMap());
    return docRef.id;
  }


  Future<void> updateTask(Task task) async {
    await _firestore.collection('tasks').doc(task.id).update(task.toMap());
  }


  Future<void> deleteTask(String taskId) async {
    await _firestore.collection('tasks').doc(taskId).delete();
  }


  Future<void> shareTask(String taskId, String email) async {

    final userQuery = await _firestore
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    if (userQuery.docs.isEmpty) {
      throw Exception('User not found');
    }

    final userId = userQuery.docs.first.id;


    await _firestore.collection('tasks').doc(taskId).update({
      'sharedWith': FieldValue.arrayUnion([userId]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}