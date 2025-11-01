import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static Future<void> verifyUserDocument(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        print('✅ Document trouvé : ${doc.data()}');
      } else {
        print('❌ Document introuvable');
      }
    } catch (e) {
      print('❌ Erreur Firestore : $e');
    }
  }
}