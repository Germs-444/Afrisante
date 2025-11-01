import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';


// AJOUTEZ CES CLASSES AVANT LA CLASSE PublicationService

class ReponseMedecin {
  final String id;
  final String publicationId;
  final String medecinId;
  final String medecinNom;
  final String contenu;
  final DateTime dateEnvoi;
  final String statut; // 'envoyé', 'lu', 'accepté'
  final String? typeReponse; // 'conseil', 'question', 'proposition_consultation'
  final bool? propositionConsultation;
  final String? tarifConsultation;
  final String? disponibilites;

  ReponseMedecin({
    required this.id,
    required this.publicationId,
    required this.medecinId,
    required this.medecinNom,
    required this.contenu,
    required this.dateEnvoi,
    this.statut = 'envoyé',
    this.typeReponse = 'conseil',
    this.propositionConsultation = false,
    this.tarifConsultation,
    this.disponibilites,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'publicationId': publicationId,
      'medecinId': medecinId,
      'medecinNom': medecinNom,
      'contenu': contenu,
      'dateEnvoi': Timestamp.fromDate(dateEnvoi),
      'statut': statut,
      'typeReponse': typeReponse,
      'propositionConsultation': propositionConsultation,
      'tarifConsultation': tarifConsultation,
      'disponibilites': disponibilites,
    };
  }
}

class ConversationMedecinPatient {
  final String id;
  final String publicationId;
  final String patientId;
  final String medecinId;
  final String medecinNom;
  final String patientNom;
  final String dernierMessage;
  final DateTime dernierMessageDate;
  final String dernierMessageExpediteur;
  final bool lu;
  final int messagesNonLus;

  ConversationMedecinPatient({
    required this.id,
    required this.publicationId,
    required this.patientId,
    required this.medecinId,
    required this.medecinNom,
    required this.patientNom,
    required this.dernierMessage,
    required this.dernierMessageDate,
    required this.dernierMessageExpediteur,
    this.lu = false,
    this.messagesNonLus = 0,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'publicationId': publicationId,
      'patientId': patientId,
      'medecinId': medecinId,
      'medecinNom': medecinNom,
      'patientNom': patientNom,
      'dernierMessage': dernierMessage,
      'dernierMessageDate': Timestamp.fromDate(dernierMessageDate),
      'dernierMessageExpediteur': dernierMessageExpediteur,
      'lu': lu,
      'messagesNonLus': messagesNonLus,
    };
  }
}
class PublicationService extends StatefulWidget {
  const PublicationService({super.key});

  @override
  State<PublicationService> createState() => _PublicationServiceState();
}

class _PublicationServiceState extends State<PublicationService> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
// AJOUTEZ CE SERVICE APRÈS PublicationService

class ReponseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ENVOYER UNE RÉPONSE À UNE PUBLICATION
  Future<void> envoyerReponse(ReponseMedecin reponse) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Médecin non connecté');

    await _firestore
        .collection('reponsesMedecins')
        .doc(reponse.id)
        .set(reponse.toFirestore());

    // Mettre à jour le compteur de réponses de la publication
    await _firestore
        .collection('publications')
        .doc(reponse.publicationId)
        .update({
      'reponsesCount': FieldValue.increment(1),
    });

    // Créer ou mettre à jour la conversation
    await _creerOuMettreAJourConversation(reponse);
  }

  // RÉCUPÉRER LES RÉPONSES D'UNE PUBLICATION
  Stream<List<ReponseMedecin>> getReponsesPourPublication(String publicationId) {
    return _firestore
        .collection('reponsesMedecins')
        .where('publicationId', isEqualTo: publicationId)
        .orderBy('dateEnvoi', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => _reponseFromFirestore(doc.data(), doc.id))
        .toList());
  }

  // RÉCUPÉRER LES RÉPONSES D'UN MÉDECIN
  Stream<List<ReponseMedecin>> getReponsesMedecin(String medecinId) {
    return _firestore
        .collection('reponsesMedecins')
        .where('medecinId', isEqualTo: medecinId)
        .orderBy('dateEnvoi', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => _reponseFromFirestore(doc.data(), doc.id))
        .toList());
  }

  // RÉCUPÉRER LES CONVERSATIONS D'UN MÉDECIN
  Stream<List<ConversationMedecinPatient>> getConversationsMedecin(String medecinId) {
    return _firestore
        .collection('conversationsMedecins')
        .where('medecinId', isEqualTo: medecinId)
        .orderBy('dernierMessageDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => _conversationFromFirestore(doc.data(), doc.id))
        .toList());
  }

  // MARQUER UNE RÉPONSE COMME LUE
  Future<void> marquerReponseCommeLue(String reponseId) async {
    await _firestore
        .collection('reponsesMedecins')
        .doc(reponseId)
        .update({'statut': 'lu'});
  }

  // CRÉER OU METTRE À JOUR UNE CONVERSATION
  Future<void> _creerOuMettreAJourConversation(ReponseMedecin reponse) async {
    // Récupérer les infos du patient depuis la publication
    final publicationDoc = await _firestore
        .collection('publications')
        .doc(reponse.publicationId)
        .get();

    if (publicationDoc.exists) {
      final publicationData = publicationDoc.data()!;
      final patientId = publicationData['patientId'];
      final patientNom = publicationData['estAnonyme']
          ? 'Patient Anonyme'
          : '${publicationData['prenom']} ${publicationData['nom']}';

      final conversationId = '${reponse.publicationId}_${reponse.medecinId}';

      await _firestore
          .collection('conversationsMedecins')
          .doc(conversationId)
          .set({
        'id': conversationId,
        'publicationId': reponse.publicationId,
        'patientId': patientId,
        'medecinId': reponse.medecinId,
        'medecinNom': reponse.medecinNom,
        'patientNom': patientNom,
        'dernierMessage': reponse.contenu.length > 100
            ? '${reponse.contenu.substring(0, 100)}...'
            : reponse.contenu,
        'dernierMessageDate': Timestamp.fromDate(DateTime.now()),
        'dernierMessageExpediteur': 'medecin',
        'lu': false,
        'messagesNonLus': 1,
      });
    }
  }

  // MÉTHODES DE CONVERSION
  ReponseMedecin _reponseFromFirestore(Map<String, dynamic> data, String id) {
    return ReponseMedecin(
      id: id,
      publicationId: data['publicationId'] ?? '',
      medecinId: data['medecinId'] ?? '',
      medecinNom: data['medecinNom'] ?? '',
      contenu: data['contenu'] ?? '',
      dateEnvoi: (data['dateEnvoi'] as Timestamp).toDate(),
      statut: data['statut'] ?? 'envoyé',
      typeReponse: data['typeReponse'],
      propositionConsultation: data['propositionConsultation'],
      tarifConsultation: data['tarifConsultation'],
      disponibilites: data['disponibilites'],
    );
  }

  ConversationMedecinPatient _conversationFromFirestore(Map<String, dynamic> data, String id) {
    return ConversationMedecinPatient(
      id: id,
      publicationId: data['publicationId'] ?? '',
      patientId: data['patientId'] ?? '',
      medecinId: data['medecinId'] ?? '',
      medecinNom: data['medecinNom'] ?? '',
      patientNom: data['patientNom'] ?? '',
      dernierMessage: data['dernierMessage'] ?? '',
      dernierMessageDate: (data['dernierMessageDate'] as Timestamp).toDate(),
      dernierMessageExpediteur: data['dernierMessageExpediteur'] ?? '',
      lu: data['lu'] ?? false,
      messagesNonLus: data['messagesNonLus'] ?? 0,
    );
  }
}
