import 'package:cloud_firestore/cloud_firestore.dart';

class MessagerieService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Méthode pour obtenir la LISTE de toutes les conversations d'un utilisateur
  Stream<QuerySnapshot> getListeConversations(String userId) {
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: userId)
        .orderBy('dernierMessageTime', descending: true)
        .snapshots();
  }

  // Récupérer les conversations d'un utilisateur
  Stream<QuerySnapshot> getConversations(String userId, String destinataireId) {
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: userId)
        .orderBy('dernierMessageTime', descending: true)
        .snapshots()
        .handleError((error) {
      print('❌ Erreur stream conversations: $error');
    });
  }

  // Créer ou récupérer une conversation
  Future<String> creerOuRecupererConversation(String userId, String medecinId, {required bool isPatient}) async {
    List<String> participants = [userId, medecinId];
    participants.sort();
    String conversationId = participants.join('_');

    final conversationRef = _firestore.collection('conversations').doc(conversationId);
    final doc = await conversationRef.get();

    if (!doc.exists) {
      final userDoc = await _firestore.collection(isPatient ? 'patients' : 'medecins').doc(userId).get();
      final autreUserDoc = await _firestore.collection(isPatient ? 'medecins' : 'patients').doc(medecinId).get();

      final userNom = userDoc.data()?['nomComplet'] ?? (isPatient ? 'Patient' : 'Médecin');
      final autreUserNom = autreUserDoc.data()?['nomComplet'] ?? (isPatient ? 'Médecin' : 'Patient');

      await conversationRef.set({
        'participants': participants,
        'patientId': isPatient ? userId : medecinId,
        'medecinId': isPatient ? medecinId : userId,
        'patientNom': isPatient ? userNom : autreUserNom,
        'medecinNom': isPatient ? autreUserNom : userNom,
        'dernierMessage': '',
        'dernierMessageTime': FieldValue.serverTimestamp(),
        'dernierMessageSender': '',
        'lu': true,
        'statut': 'active',
        'dateCreation': FieldValue.serverTimestamp(),
      });
    }

    return conversationId;
  }

  // Envoyer un message
  Future<void> envoyerMessage({
    required String conversationId,
    required String expediteurId,
    required String destinataireId,
    required String message,
    required bool isPatientExpediteur,
  }) async {
    final timestamp = FieldValue.serverTimestamp();

    await _firestore.collection('messages').add({
      'conversationId': conversationId,
      'expediteurId': expediteurId,
      'destinataireId': destinataireId,
      'message': message,
      'timestamp': timestamp,
      'lu': false,
      'senderType': isPatientExpediteur ? 'patient' : 'medecin',
    });

    await _firestore.collection('conversations').doc(conversationId).update({
      'dernierMessage': message,
      'dernierMessageTime': timestamp,
      'dernierMessageSender': isPatientExpediteur ? 'patient' : 'medecin',
      'lu': false,
    });
  }

  // Récupérer les messages d'une conversation
  Stream<QuerySnapshot> getMessages(String conversationId) {
    return _firestore
        .collection('messages')
        .where('conversationId', isEqualTo: conversationId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .handleError((error) {
      print('❌ Erreur stream messages: $error');
    });
  }

  // MÉTHODE MANQUANTE - AJOUTEZ CELLE-CI :
  Future<void> marquerMessagesCommeLus(String conversationId, String userId) async {
    try {
      final messages = await _firestore
          .collection('messages')
          .where('conversationId', isEqualTo: conversationId)
          .where('expediteurId', isNotEqualTo: userId)
          .where('lu', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (var doc in messages.docs) {
        batch.update(doc.reference, {'lu': true});
      }
      await batch.commit();

      await _firestore.collection('conversations').doc(conversationId).update({
        'lu': true,
      });

      print(' Messages marqués comme lus pour la conversation $conversationId');
    } catch (e) {
      print(' Erreur marquage messages lus: $e');
      throw e;
    }
  }

  // Méthode alternative (si vous préférez utiliser marquerCommeLus)
  Future<void> marquerCommeLus(String conversationId, String userId) async {
    await marquerMessagesCommeLus(conversationId, userId);
  }

  // Méthodes de suppression et archivage
  Future<void> supprimerConversation(String conversationId) async {
    try {
      final messages = await _firestore
          .collection('messages')
          .where('conversationId', isEqualTo: conversationId)
          .get();

      final batch = _firestore.batch();
      for (var doc in messages.docs) {
        batch.delete(doc.reference);
      }

      batch.delete(_firestore.collection('conversations').doc(conversationId));
      await batch.commit();

      print(' Conversation $conversationId supprimée avec succès');
    } catch (e) {
      print(' Erreur suppression conversation: $e');
      throw e;
    }
  }

  Future<void> archiverConversation(String conversationId) async {
    try {
      await _firestore.collection('conversations').doc(conversationId).update({
        'statut': 'archivee',
        'dateArchivage': FieldValue.serverTimestamp(),
      });

      print(' Conversation $conversationId archivée avec succès');
    } catch (e) {
      print(' Erreur archivage conversation: $e');
      throw e;
    }
  }
}