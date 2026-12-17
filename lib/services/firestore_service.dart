
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Gets the current user's database collection.
  CollectionReference<Map<String, dynamic>> getUserCollection(
      String collectionName,
      ) {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to continue.');
    }

    return _db
        .collection('users')
        .doc(user.uid)
        .collection(collectionName);
  }

  // Adds a new record.
  Future<void> addRecord(
      String collectionName,
      Map<String, dynamic> data,
      ) async {
    await getUserCollection(collectionName).add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Gets records and listens for database changes.
  Stream<QuerySnapshot<Map<String, dynamic>>> getRecords(
      String collectionName,
      ) {
    return getUserCollection(collectionName)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Updates an existing record.
  Future<void> updateRecord(
      String collectionName,
      String documentId,
      Map<String, dynamic> data,
      ) async {
    await getUserCollection(collectionName)
        .doc(documentId)
        .update(data);
  }

  // Deletes a record.
  Future<void> deleteRecord(
      String collectionName,
      String documentId,
      ) async {
    await getUserCollection(collectionName)
        .doc(documentId)
        .delete();
  }
}

