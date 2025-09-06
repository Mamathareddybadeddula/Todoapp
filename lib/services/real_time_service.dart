import 'package:firebase_database/firebase_database.dart';

class RealTimeService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;


  Stream<Map<String, dynamic>> watchTaskUpdates(String taskId) {
    return _database
        .ref()
        .child('task_updates')
        .child(taskId)
        .onValue
        .map((event) => Map<String, dynamic>.from(event.snapshot.value as Map? ?? {}));
  }


  Future<void> sendTaskUpdate(String taskId, Map<String, dynamic> update) async {
    await _database
        .ref()
        .child('task_updates')
        .child(taskId)
        .update(update);
  }
}
