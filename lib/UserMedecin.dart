import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// MODÈLES DE DONNÉES
class Medecin {
  final String uid;
  final String nom;
  final String prenom;
  final String specialite;
  final String email;

  Medecin({
    required this.uid,
    required this.nom,
    required this.prenom,
    required this.specialite,
    required this.email,
  });

  String get fullName => 'Dr. $prenom $nom';

  factory Medecin.fromFirestore(Map<String, dynamic> data, String uid) {
    return Medecin(
      uid: uid,
      nom: data['nom'] ?? '',
      prenom: data['prenom'] ?? '',
      specialite: data['specialite'] ?? '',
      email: data['email'] ?? '',
    );
  }
}

class Patient {
  final String uid;
  final String nom;
  final String prenom;
  final DateTime dateNaissance;
  final String sexe;
  final String groupeSanguin;
  final String telephone;
  final String email;
  final String adresse;
  final bool hasUnreadMessages;
  final bool hasUnreadNotifications;
  final DateTime? createdAt;
  final String? medecinId;
  final String? antecedentsMedicaux;
  final String? allergies;

  Patient({
    required this.uid,
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
    required this.sexe,
    this.groupeSanguin = '',
    this.telephone = '',
    this.email = '',
    this.adresse = '',
    this.hasUnreadMessages = false,
    this.hasUnreadNotifications = false,
    this.createdAt,
    this.medecinId,
    this.antecedentsMedicaux,
    this.allergies,
  });

  String get fullName => '$prenom $nom';

  int get age {
    final now = DateTime.now();
    int age = now.year - dateNaissance.year;
    if (now.month < dateNaissance.month ||
        (now.month == dateNaissance.month && now.day < dateNaissance.day)) {
      age--;
    }
    return age;
  }

  factory Patient.fromFirestore(Map<String, dynamic> data, String uid) {
    DateTime dateNaissance;
    if (data['dateNaissance'] is String) {
      try {
        final parts = data['dateNaissance'].split('/');
        if (parts.length == 3) {
          dateNaissance = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
        } else {
          dateNaissance = DateTime(2000);
        }
      } catch (e) {
        dateNaissance = DateTime(2000);
      }
    } else if (data['dateNaissance'] is Timestamp) {
      dateNaissance = (data['dateNaissance'] as Timestamp).toDate();
    } else {
      dateNaissance = DateTime(2000);
    }

    DateTime? createdAt;
    if (data['dateCreation'] != null) {
      createdAt = (data['dateCreation'] as Timestamp).toDate();
    } else if (data['createdAt'] != null) {
      createdAt = (data['createdAt'] as Timestamp).toDate();
    }

    return Patient(
      uid: uid,
      nom: data['nom'] ?? data['Nom'] ?? '',
      prenom: data['prenom'] ?? data['prenom'] ?? '',
      dateNaissance: dateNaissance,
      sexe: data['sexe'] ?? data['Sexe'] ?? '',
      groupeSanguin: data['groupeSanguin'] ?? data['groupeSanguin'] ?? '',
      telephone: data['telephone'] ?? data['telephone'] ?? '',
      email: data['email'] ?? data['email'] ?? '',
      adresse: data['adresse'] ?? data['adresse'] ?? '',
      hasUnreadMessages: data['hasUnreadMessages'] ?? false,
      hasUnreadNotifications: data['hasUnreadNotifications'] ?? false,
      medecinId: data['medecinId'],
      createdAt: createdAt,
      antecedentsMedicaux: data['antecedentsMedicaux'] ?? '',
      allergies: data['allergies'] ?? '',
    );
  }
}

class RendezVous {
  final String id;
  final String patientId;
  final DateTime dateHeure;
  final String type;
  final String notes;
  final String statut;
  final String? createdBy;
  final DateTime? createdAt;
  final String? patientName;
  final String? medecinName;

  RendezVous({
    required this.id,
    required this.patientId,
    required this.dateHeure,
    required this.type,
    required this.notes,
    this.statut = 'planifié',
    this.createdBy,
    this.createdAt,
    this.patientName,
    this.medecinName,
  });

  factory RendezVous.fromFirestore(Map<String, dynamic> data, String id) {
    return RendezVous(
      id: id,
      patientId: data['patientId'] ?? '',
      dateHeure: (data['dateHeure'] as Timestamp).toDate(),
      type: data['type'] ?? 'Consultation',
      notes: data['notes'] ?? '',
      statut: data['statut'] ?? 'planifié',
      createdBy: data['createdBy'],
      createdAt: data['createdAt'] != null ? (data['createdAt'] as Timestamp).toDate() : null,
      patientName: data['patientName'],
      medecinName: data['medecinName'],
    );
  }
}

class Consultation {
  final String id;
  final String patientId;
  final DateTime date;
  final String motif;
  final String diagnostic;
  final String prescription;
  final String notes;
  final String? medecinId;
  final DateTime? createdAt;
  final String? patientName;
  final String? medecinName;

  Consultation({
    required this.id,
    required this.patientId,
    required this.date,
    required this.motif,
    required this.diagnostic,
    required this.prescription,
    required this.notes,
    this.medecinId,
    this.createdAt,
    this.patientName,
    this.medecinName,
  });

  factory Consultation.fromFirestore(Map<String, dynamic> data, String id) {
    return Consultation(
      id: id,
      patientId: data['patientId'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      motif: data['motif'] ?? '',
      diagnostic: data['diagnostic'] ?? '',
      prescription: data['prescription'] ?? '',
      notes: data['notes'] ?? '',
      medecinId: data['medecinId'],
      createdAt: data['createdAt'] != null ? (data['createdAt'] as Timestamp).toDate() : null,
      patientName: data['patientName'],
      medecinName: data['medecinName'],
    );
  }
}

class Message {
  final String id;
  final String patientId;
  final String medecinId;
  final String expediteurId;
  final String expediteurType;
  final String contenu;
  final DateTime timestamp;
  final bool lu;

  Message({
    required this.id,
    required this.patientId,
    required this.medecinId,
    required this.expediteurId,
    required this.expediteurType,
    required this.contenu,
    required this.timestamp,
    this.lu = false,
  });

  factory Message.fromFirestore(Map<String, dynamic> data, String id) {
    return Message(
      id: id,
      patientId: data['patientId'] ?? '',
      medecinId: data['medecinId'] ?? '',
      expediteurId: data['expediteurId'] ?? '',
      expediteurType: data['expediteurType'] ?? '',
      contenu: data['contenu'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      lu: data['lu'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'patientId': patientId,
      'medecinId': medecinId,
      'expediteurId': expediteurId,
      'expediteurType': expediteurType,
      'contenu': contenu,
      'timestamp': Timestamp.fromDate(timestamp),
      'lu': lu,
    };
  }
}

// SERVICE FIRESTORE COMPLET
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // PATIENTS
  Stream<List<Patient>> getPatients() {
    return _firestore
        .collection('patients')
        .snapshots()
        .map((snapshot) {
      final patients = snapshot.docs
          .map((doc) => Patient.fromFirestore(doc.data(), doc.id))
          .toList();
      patients.sort((a, b) => a.nom.compareTo(b.nom));
      return patients;
    });
  }

  // RENDEZ-VOUS
  Future<void> createRendezVous(RendezVous rendezVous, String patientName, String medecinName) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Non connecté');

    await _firestore.collection('rendezvous').doc(rendezVous.id).set({
      'id': rendezVous.id,
      'patientId': rendezVous.patientId,
      'dateHeure': Timestamp.fromDate(rendezVous.dateHeure),
      'type': rendezVous.type,
      'notes': rendezVous.notes,
      'statut': rendezVous.statut,
      'createdBy': currentUser.uid,
      'patientName': patientName,
      'medecinName': medecinName,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _notifierPatient(
      rendezVous.patientId,
      'rendezvous',
      'Nouveau Rendez-vous',
      'Le Dr. $medecinName a planifié un rendez-vous pour le ${DateFormat('dd/MM/yyyy à HH:mm').format(rendezVous.dateHeure)}',
      {
        'rendezvousId': rendezVous.id,
        'dateHeure': Timestamp.fromDate(rendezVous.dateHeure),
        'type': rendezVous.type,
        'medecinName': medecinName,
      },
    );
  }

  Stream<List<RendezVous>> getRendezVousByPatient(String patientId) {
    return _firestore
        .collection('rendezvous')
        .where('patientId', isEqualTo: patientId)
        .orderBy('dateHeure', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => RendezVous.fromFirestore(doc.data(), doc.id))
        .toList());
  }

  Stream<List<RendezVous>> getRendezVousForMedecin() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('rendezvous')
        .where('createdBy', isEqualTo: currentUser.uid)
        .orderBy('dateHeure', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => RendezVous.fromFirestore(doc.data(), doc.id))
        .toList());
  }

  // CONSULTATIONS
  Future<void> createConsultation(Consultation consultation, String patientName, String medecinName) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Non connecté');

    await _firestore.collection('consultations').doc(consultation.id).set({
      'id': consultation.id,
      'patientId': consultation.patientId,
      'date': Timestamp.fromDate(consultation.date),
      'motif': consultation.motif,
      'diagnostic': consultation.diagnostic,
      'prescription': consultation.prescription,
      'notes': consultation.notes,
      'medecinId': currentUser.uid,
      'patientName': patientName,
      'medecinName': medecinName,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _notifierPatient(
      consultation.patientId,
      'consultation',
      'Nouvelle Consultation',
      'Le Dr. $medecinName a enregistré une nouvelle consultation',
      {
        'consultationId': consultation.id,
        'date': Timestamp.fromDate(consultation.date),
        'motif': consultation.motif,
        'medecinName': medecinName,
      },
    );
  }

  Stream<List<Consultation>> getConsultationsByPatient(String patientId) {
    return _firestore
        .collection('consultations')
        .where('patientId', isEqualTo: patientId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Consultation.fromFirestore(doc.data(), doc.id))
        .toList());
  }

  Stream<List<Consultation>> getConsultationsForMedecin() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('consultations')
        .where('medecinId', isEqualTo: currentUser.uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Consultation.fromFirestore(doc.data(), doc.id))
        .toList());
  }

  // MESSAGERIE
  Stream<List<Message>> getMessagesWithPatient(String patientId) {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('messages')
        .where('patientId', isEqualTo: patientId)
        .where('medecinId', isEqualTo: currentUser.uid)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Message.fromFirestore(doc.data(), doc.id))
        .toList());
  }

  Future<void> envoyerMessageMedecin(String patientId, String contenu) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Non connecté');

    final messageId = DateTime.now().millisecondsSinceEpoch.toString();

    await _firestore.collection('messages').doc(messageId).set({
      'id': messageId,
      'patientId': patientId,
      'medecinId': currentUser.uid,
      'expediteurId': currentUser.uid,
      'expediteurType': 'medecin',
      'contenu': contenu,
      'timestamp': FieldValue.serverTimestamp(),
      'lu': false,
    });

    // Marquer que le patient a des messages non lus
    await _firestore.collection('patients').doc(patientId).update({
      'hasUnreadMessages': true,
    });
  }

  Future<void> marquerMessagesLus(String patientId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    final messagesSnapshot = await _firestore
        .collection('messages')
        .where('patientId', isEqualTo: patientId)
        .where('medecinId', isEqualTo: currentUser.uid)
        .where('expediteurType', isEqualTo: 'patient')
        .where('lu', isEqualTo: false)
        .get();

    final batch = _firestore.batch();
    for (final doc in messagesSnapshot.docs) {
      batch.update(doc.reference, {'lu': true});
    }

    if (messagesSnapshot.docs.isNotEmpty) {
      await batch.commit();
    }

    // Mettre à jour le statut du patient
    await _firestore.collection('patients').doc(patientId).update({
      'hasUnreadMessages': false,
    });
  }

  // NOTIFICATIONS PATIENTS
  Future<void> _notifierPatient(String patientId, String type, String titre, String message, Map<String, dynamic> data) async {
    final notificationId = DateTime.now().millisecondsSinceEpoch.toString();

    await _firestore
        .collection('patients')
        .doc(patientId)
        .collection('notifications')
        .doc(notificationId)
        .set({
      'id': notificationId,
      'type': type,
      'titre': titre,
      'message': message,
      'date': FieldValue.serverTimestamp(),
      'lu': false,
      'data': data,
    });

    await _firestore.collection('patients').doc(patientId).update({
      'hasUnreadNotifications': true, // CORRECTION: a été corrigé
    });
  }

  Stream<List<dynamic>> getNotifications(String patientId) {
    return _firestore
        .collection('patients')
        .doc(patientId)
        .collection('notifications')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // STATISTIQUES
  Future<int> getPatientsCount() async {
    final snapshot = await _firestore.collection('patients').count().get();
    return snapshot.count ?? 0;
  }

  Future<int> getRdvTodayCount() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return 0;

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final snapshot = await _firestore
        .collection('rendezvous')
        .where('createdBy', isEqualTo: currentUser.uid)
        .where('dateHeure', isGreaterThanOrEqualTo: startOfDay)
        .where('dateHeure', isLessThanOrEqualTo: endOfDay)
        .where('statut', whereIn: ['planifié', 'confirmé'])
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  Future<List<RendezVous>> getRdvToday() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return [];

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final snapshot = await _firestore
        .collection('rendezvous')
        .where('createdBy', isEqualTo: currentUser.uid)
        .where('dateHeure', isGreaterThanOrEqualTo: startOfDay)
        .where('dateHeure', isLessThanOrEqualTo: endOfDay)
        .where('statut', whereIn: ['planifié', 'confirmé'])
        .orderBy('dateHeure')
        .limit(3)
        .get();

    return snapshot.docs.map((doc) => RendezVous.fromFirestore(doc.data(), doc.id)).toList();
  }

  Future<List<Patient>> getRecentPatients() async {
    final snapshot = await _firestore
        .collection('patients')
        .orderBy('createdAt', descending: true)
        .limit(3)
        .get();

    return snapshot.docs.map((doc) => Patient.fromFirestore(doc.data(), doc.id)).toList();
  }
}

// MESSAGERIE MÉDECIN
class MessagerieMedecin extends StatefulWidget {
  final Patient? patient;

  const MessagerieMedecin({Key? key, this.patient}) : super(key: key);

  @override
  State<MessagerieMedecin> createState() => _MessagerieMedecinState();
}

class _MessagerieMedecinState extends State<MessagerieMedecin> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Patient> _patients = [];
  Patient? _selectedPatient;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPatients();
    // Si un patient est passé en paramètre, le sélectionner directement
    if (widget.patient != null) {
      _selectedPatient = widget.patient;
      _marquerMessagesLus();
    }
  }

  Future<void> _loadPatients() async {
    try {
      final patientsStream = _firestoreService.getPatients();
      patientsStream.listen((patients) {
        setState(() {
          _patients = patients;
          _isLoading = false;
        });
      });
    } catch (e) {
      print('Erreur chargement patients: $e');
      setState(() { _isLoading = false; });
    }
  }

  Future<void> _marquerMessagesLus() async {
    if (_selectedPatient != null) {
      await _firestoreService.marquerMessagesLus(_selectedPatient!.uid);
    }
  }

  Future<void> _envoyerMessage() async {
    if (_messageController.text.trim().isEmpty || _selectedPatient == null) return;

    try {
      await _firestoreService.envoyerMessageMedecin(
          _selectedPatient!.uid,
          _messageController.text.trim()
      );
      _messageController.clear();

      // Faire défiler vers le bas
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur envoi message: $e'))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _selectedPatient != null
            ? Text('Messagerie - ${_selectedPatient!.fullName}')
            : Text('Messagerie'),
        actions: [
          if (_selectedPatient != null)
            IconButton(
              icon: Icon(Icons.info_outline),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PatientDetailScreen(patient: _selectedPatient!),
                  ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Sélecteur de patient
          if (_selectedPatient == null) ...[
            _buildPatientSelector(),
          ] else ...[
            _buildCurrentPatientHeader(),
          ],

          // Messages
          Expanded(
            child: _selectedPatient == null
                ? _buildNoPatientSelected()
                : _buildMessagesList(),
          ),

          // Input message
          if (_selectedPatient != null) _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildPatientSelector() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    return Expanded(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Sélectionnez un patient pour commencer la conversation',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: _patients.length,
              itemBuilder: (context, index) {
                final patient = _patients[index];
                return Card(
                  margin: EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue[100],
                      child: Text(patient.prenom.substring(0, 1).toUpperCase()),
                    ),
                    title: Text(patient.fullName),
                    subtitle: Text('${patient.age} ans • ${patient.sexe}'),
                    trailing: patient.hasUnreadMessages
                        ? Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.message, color: Colors.white, size: 12),
                    )
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedPatient = patient;
                      });
                      _marquerMessagesLus();
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPatientHeader() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        border: Border(bottom: BorderSide(color: Colors.blue[100]!)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.blue[100],
            child: Text(_selectedPatient!.prenom.substring(0, 1).toUpperCase()),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_selectedPatient!.fullName, style: TextStyle(fontWeight: FontWeight.bold)),
                Text('${_selectedPatient!.age} ans • ${_selectedPatient!.sexe}', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.close),
            onPressed: () {
              setState(() {
                _selectedPatient = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNoPatientSelected() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.message, size: 64, color: Colors.grey[300]),
          SizedBox(height: 16),
          Text(
            'Aucun patient sélectionné',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          SizedBox(height: 8),
          Text(
            'Veuillez sélectionner un patient pour voir les messages',
            style: TextStyle(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList() {
    return StreamBuilder<List<Message>>(
      stream: _firestoreService.getMessagesWithPatient(_selectedPatient!.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Erreur de chargement des messages'));
        }

        final messages = snapshot.data ?? [];

        if (messages.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[300]),
                SizedBox(height: 16),
                Text(
                  'Aucun message',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                SizedBox(height: 8),
                Text(
                  'Envoyez votre premier message à ${_selectedPatient!.prenom}',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          controller: _scrollController,
          padding: EdgeInsets.all(16),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];
            final isMedecin = message.expediteurType == 'medecin';

            return Container(
              margin: EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: isMedecin ? MainAxisAlignment.end : MainAxisAlignment.start,
                children: [
                  if (!isMedecin) ...[
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.green[100],
                      child: Text(_selectedPatient!.prenom.substring(0, 1), style: TextStyle(fontSize: 12)),
                    ),
                    SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isMedecin ? Colors.blue[500] : Colors.grey[200],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        message.contenu,
                        style: TextStyle(
                          color: isMedecin ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  if (isMedecin) ...[
                    SizedBox(width: 8),
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.blue[100],
                      child: Icon(Icons.person, size: 16, color: Colors.blue),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Tapez votre message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onSubmitted: (_) => _envoyerMessage(),
            ),
          ),
          SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: Colors.blue[500],
            child: IconButton(
              icon: Icon(Icons.send, color: Colors.white),
              onPressed: _envoyerMessage,
            ),
          ),
        ],
      ),
    );
  }
}

// INTERFACE MÉDECIN - PAGE PRINCIPALE
class UserMedecin extends StatefulWidget {
  const UserMedecin({Key? key}) : super(key: key);

  @override
  State<UserMedecin> createState() => _UserMedecinState();
}

class _UserMedecinState extends State<UserMedecin> {
  int _currentIndex = 0;
  File? _localProfileImage;
  Medecin? _medecin;
  bool _isLoading = true;
  final User? _currentUser = FirebaseAuth.instance.currentUser;

  final List<Widget> _pages = [
    DashboardPage(),
    PatientsPage(),
    AppointmentsPage(),
    MedicalRecordsPage(),
    PrescriptionsPage(),
  ];

  @override
  void initState() {
    super.initState();
    _loadMedecinData();
  }

  Future<void> _loadMedecinData() async {
    if (_currentUser == null) return;

    setState(() { _isLoading = true; });

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('medecins')
          .doc(_currentUser.uid)
          .get();

      if (snapshot.exists) {
        setState(() {
          _medecin = Medecin.fromFirestore(snapshot.data() as Map<String, dynamic>, snapshot.id);
        });
      }
      await _loadLocalImage();
    } catch (e) {
      print('Erreur chargement médecin: $e');
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  Future<void> _loadLocalImage() async {
    final prefs = await SharedPreferences.getInstance();
    final imagePath = prefs.getString('profile_image_path_${_currentUser?.uid}');
    if (imagePath != null && File(imagePath).existsSync()) {
      setState(() { _localProfileImage = File(imagePath); });
    }
  }

  Future<void> _saveLocalImage(File imageFile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image_path_${_currentUser?.uid}', imageFile.path);
    setState(() { _localProfileImage = imageFile; });
  }

  Future<void> _removeLocalImage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('profile_image_path_${_currentUser?.uid}');
    setState(() { _localProfileImage = null; });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      await _saveLocalImage(File(pickedFile.path));
    }
  }

  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Déconnexion'),
        content: Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Annuler')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
              Navigator.pushNamedAndRemoveUntil(context, '/ConnexionMedecin', (route) => false);
            },
            child: Text('Déconnexion'),
          ),
        ],
      ),
    );
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(Icons.photo_library),
            title: Text('Choisir depuis la galerie'),
            onTap: () { Navigator.pop(context); _pickImage(); },
          ),
          if (_localProfileImage != null)
            ListTile(
              leading: Icon(Icons.delete, color: Colors.red),
              title: Text('Supprimer la photo', style: TextStyle(color: Colors.red)),
              onTap: () { Navigator.pop(context); _removeLocalImage(); },
            ),
          ListTile(
            leading: Icon(Icons.cancel),
            title: Text('Annuler'),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_medecin == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Profil médecin non trouvé'),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/MedecinInscription'),
                child: Text('Compléter le profil'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 3,
        title: Row(
          children: [
            GestureDetector(
              onTap: _showImageOptions,
              child: CircleAvatar(
                radius: 22,
                backgroundImage: _localProfileImage != null ? FileImage(_localProfileImage!) : null,
                child: _localProfileImage == null ? Icon(Icons.person, size: 24, color: Colors.white) : null,
              ),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_medecin!.fullName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                Text(_medecin!.specialite, style: TextStyle(fontSize: 14, color: Colors.grey)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                Icon(Icons.message),
                // Vous pouvez ajouter un badge pour les messages non lus ici
              ],
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MessagerieMedecin()),
              );
            },
          ),
          IconButton(icon: Icon(Icons.logout, color: Colors.red), onPressed: _logout),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue[600],
        unselectedItemColor: Colors.grey[600],
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Tableau de bord'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Patients'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Rendez-vous'),
          BottomNavigationBarItem(icon: Icon(Icons.medical_services), label: 'Dossiers'),
          BottomNavigationBarItem(icon: Icon(Icons.description), label: 'Ordonnances'),
        ],
      ),
      drawer: _buildDrawer(),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            accountName: Text(_medecin!.fullName),
            accountEmail: Text(_medecin!.specialite),
            currentAccountPicture: GestureDetector(
              onTap: _showImageOptions,
              child: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: _localProfileImage != null ? FileImage(_localProfileImage!) : null,
                child: _localProfileImage == null ? Icon(Icons.person, color: Colors.blue) : null,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                ListTile(
                    leading: Icon(Icons.person),
                    title: Text('Mon Profil'),
                    onTap: () => Navigator.pop(context)
                ),
                ListTile(
                    leading: Icon(Icons.photo_camera),
                    title: Text('Changer la photo'),
                    onTap: () { Navigator.pop(context); _showImageOptions(); }
                ),
                ListTile(
                    leading: Icon(Icons.message),
                    title: Text('Messagerie'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => MessagerieMedecin()),
                      );
                    }
                ),
                ListTile(
                    leading: Icon(Icons.settings),
                    title: Text('Paramètres'),
                    onTap: () => Navigator.pop(context)
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// DASHBOARD PAGE (inchangé)
class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final FirestoreService _firestoreService = FirestoreService();
  int _patientsCount = 0;
  int _rdvTodayCount = 0;
  List<RendezVous> _rdvToday = [];
  List<Patient> _recentPatients = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final patientsCount = await _firestoreService.getPatientsCount();
      final rdvTodayCount = await _firestoreService.getRdvTodayCount();
      final rdvToday = await _firestoreService.getRdvToday();
      final recentPatients = await _firestoreService.getRecentPatients();

      setState(() {
        _patientsCount = patientsCount;
        _rdvTodayCount = rdvTodayCount;
        _rdvToday = rdvToday;
        _recentPatients = recentPatients;
        _isLoading = false;
      });
    } catch (e) {
      print('Erreur chargement dashboard: $e');
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            SizedBox(height: 24),
            _buildKPICards(),
            SizedBox(height: 24),
            _buildUpcomingEvents(),
            SizedBox(height: 24),
            _buildRecentPatients(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tableau de Bord', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.grey[800])),
        SizedBox(height: 8),
        Text('Bienvenue dans votre espace professionnel', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildKPICards() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.0,
      children: [
        _buildKPICard(
          title: 'Patients',
          value: _patientsCount.toString(),
          icon: Icons.people_outline,
          gradient: LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF7C73E6)]),
        ),
        _buildKPICard(
          title: 'RDV Aujourd\'hui',
          value: _rdvTodayCount.toString(),
          icon: Icons.calendar_today,
          gradient: LinearGradient(colors: [Color(0xFF10B981), Color(0xFF34D399)]),
        ),
      ],
    );
  }

  Widget _buildKPICard({required String title, required String value, required IconData icon, required Gradient gradient}) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Color(0xFF4F46E5).withValues(alpha: 0.3), blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Color(0x20FFFFFF), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            Spacer(),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(title, style: TextStyle(fontSize: 12, color: Color(0xE6FFFFFF)), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingEvents() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Color(0xFF000000).withValues(alpha:0.1), blurRadius: 10, offset: Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.event_note, color: Colors.blue[600]),
            SizedBox(width: 8),
            Text('Événements à venir', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800])),
          ]),
          SizedBox(height: 16),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 200),
            child: ListView(
              shrinkWrap: true,
              children: [
                ..._rdvToday.map((rdv) => _buildEventItem(rdv)).toList(),
                if (_rdvToday.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text('Aucun rendez-vous aujourd\'hui', style: TextStyle(color: Color(0xFF6B7280))),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventItem(RendezVous rdv) {
    return FutureBuilder<Patient?>(
      future: _getPatientInfo(rdv.patientId),
      builder: (context, snapshot) {
        final patient = snapshot.data;
        return Container(
          margin: EdgeInsets.only(bottom: 8),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(color: Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              Container(width: 4, height: 32, decoration: BoxDecoration(color: Color(0xFF3B82F6), borderRadius: BorderRadius.circular(2))),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(patient?.fullName ?? 'Patient', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                    SizedBox(height: 2),
                    Text('${DateFormat('HH:mm').format(rdv.dateHeure)} - ${rdv.type}', style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecentPatients() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Color(0xFF000000).withValues(alpha: 0.1), blurRadius: 10, offset: Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Patients Récents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800])),
          SizedBox(height: 16),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 200),
            child: ListView(
              shrinkWrap: true,
              children: [
                ..._recentPatients.map((patient) => _buildPatientItem(patient)).toList(),
                if (_recentPatients.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text('Aucun patient récent', style: TextStyle(color: Color(0xFF6B7280))),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientItem(Patient patient) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(color: Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(12), border: Border.all(color: Color(0xFFE5E7EB))),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Color(0xFFDBEAFE),
            child: Text(patient.prenom.substring(0, 1), style: TextStyle(color: Color(0xFF1E40AF), fontSize: 12)),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(patient.fullName, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('${patient.age} ans • ${patient.sexe}', style: TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Color(0xFF9CA3AF), size: 20),
        ],
      ),
    );
  }

  Future<Patient?> _getPatientInfo(String patientId) async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('patients').doc(patientId).get();
      if (snapshot.exists) return Patient.fromFirestore(snapshot.data() as Map<String, dynamic>, snapshot.id);
    } catch (e) { print('Erreur chargement patient: $e'); }
    return null;
  }
}

// PATIENTS PAGE (avec correction de la navigation messagerie)
class PatientsPage extends StatefulWidget {
  @override
  State<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<PatientsPage> {
  final FirestoreService _firestoreService = FirestoreService();
  late Stream<List<Patient>> _patientsStream;
  List<Patient> _filteredPatients = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _patientsStream = _firestoreService.getPatients();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    _patientsStream.listen((patients) {
      final query = _searchController.text.toLowerCase();
      setState(() {
        _filteredPatients = patients.where((patient) {
          final fullName = '${patient.prenom} ${patient.nom}'.toLowerCase();
          return fullName.contains(query) || patient.nom.toLowerCase().contains(query) || patient.prenom.toLowerCase().contains(query);
        }).toList();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: StreamBuilder<List<Patient>>(
              stream: _patientsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Erreur: ${snapshot.error}'));
                }
                final patients = _searchController.text.isEmpty ? snapshot.data ?? [] : _filteredPatients;
                return patients.isEmpty ? _buildEmptyState() : _buildPatientsList(patients);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _creerRendezVous,
        child: const Icon(Icons.calendar_today),
        tooltip: 'Créer un rendez-vous',
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Rechercher un patient...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 80, color: Colors.grey[300]),
          SizedBox(height: 16),
          Text('Aucun patient trouvé', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
          SizedBox(height: 8),
          Text(
            _searchController.text.isEmpty ? 'Aucun patient inscrit pour le moment' : 'Aucun résultat pour "${_searchController.text}"',
            style: TextStyle(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPatientsList(List<Patient> patients) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: patients.length,
      itemBuilder: (context, index) {
        final patient = patients[index];
        return PatientCard(
          patient: patient,
          onTap: () => _navigateToPatientDetail(patient),
          onMessageTap: () => _ouvrirMessageriePatient(patient),
        );
      },
    );
  }

  void _navigateToPatientDetail(Patient patient) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => PatientDetailScreen(patient: patient)));
  }

  void _ouvrirMessageriePatient(Patient patient) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MessagerieMedecin(patient: patient),
      ),
    );
  }

  void _creerRendezVous() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Créer un rendez-vous'),
        content: const Text('Sélectionnez d\'abord un patient depuis la liste'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }
}

// CARTE PATIENT (inchangé)
class PatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback onTap;
  final VoidCallback onMessageTap;

  const PatientCard({
    Key? key,
    required this.patient,
    required this.onTap,
    required this.onMessageTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 10,
              backgroundColor: Colors.blue[100],
              child: Text(patient.prenom.substring(0, 1).toUpperCase(), style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
            ),
            if (patient.hasUnreadMessages)
              Positioned(
                right: 0, top: 0,
                child: GestureDetector(
                  onTap: onMessageTap,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: Icon(Icons.message, color: Colors.white, size: 12),
                  ),
                ),
              ),
          ],
        ),
        title: Text(patient.fullName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text('${patient.age} ans • ${patient.sexe}'),
            if (patient.groupeSanguin.isNotEmpty) Text('Groupe sanguin: ${patient.groupeSanguin}'),
          ],
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

// ÉCRAN DÉTAIL PATIENT COMPLET (avec correction navigation messagerie)
class PatientDetailScreen extends StatefulWidget {
  final Patient patient;
  const PatientDetailScreen({Key? key, required this.patient}) : super(key: key);

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  int _currentIndex = 0;
  late Stream<List<RendezVous>> _rendezVousStream;
  late Stream<List<Consultation>> _consultationsStream;
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  Medecin? _medecin;

  @override
  void initState() {
    super.initState();
    _rendezVousStream = _firestoreService.getRendezVousByPatient(widget.patient.uid);
    _consultationsStream = _firestoreService.getConsultationsByPatient(widget.patient.uid);
    _loadMedecinData();
  }

  Future<void> _loadMedecinData() async {
    if (_currentUser == null) return;
    try {
      final snapshot = await FirebaseFirestore.instance.collection('medecins').doc(_currentUser.uid).get();
      if (snapshot.exists) {
        setState(() { _medecin = Medecin.fromFirestore(snapshot.data() as Map<String, dynamic>, snapshot.id); });
      }
    } catch (e) { print('Erreur chargement médecin: $e'); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.patient.fullName),
        actions: [
          IconButton(
            icon: Stack(children: [
              Icon(Icons.message),
              if (widget.patient.hasUnreadMessages)
                Positioned(right: 0, top: 0, child: Container(padding: EdgeInsets.all(2), decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle), width: 8, height: 8)),
            ]),
            onPressed: _ouvrirMessagerie,
          ),
        ],
      ),
      body: Column(children: [
        _buildPatientHeader(),
        _buildTabBar(),
        Expanded(child: _buildTabContent()),
      ]),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildPatientHeader() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(12)),
      margin: EdgeInsets.all(16),
      child: Row(children: [
        Stack(children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.blue[100],
            child: Text(widget.patient.prenom.substring(0, 1).toUpperCase(), style: TextStyle(fontSize: 24, color: Colors.blue, fontWeight: FontWeight.bold)),
          ),
          if (widget.patient.hasUnreadMessages)
            Positioned(
              right: 0, bottom: 0,
              child: Container(padding: EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle), child: Icon(Icons.message, color: Colors.white, size: 16)),
            ),
        ]),
        SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.patient.fullName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('${widget.patient.age} ans • ${widget.patient.sexe}'),
            Text('Groupe sanguin: ${widget.patient.groupeSanguin}'),
            SizedBox(height: 8),
            Row(children: [
              Expanded(child: ElevatedButton.icon(onPressed: _creerRendezVous, icon: Icon(Icons.calendar_today, size: 16), label: Text('Créer RDV'), style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 8),))),
              SizedBox(width: 8),
              Expanded(child: ElevatedButton.icon(onPressed: _creerConsultation, icon: Icon(Icons.note_add, size: 16), label: Text('Consultation'), style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 8)))),
              SizedBox(width: 8),
              Expanded(child: ElevatedButton.icon(onPressed: _ouvrirMessagerie, icon: Icon(Icons.message, size: 16), label: Text('Message'), style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 8)))),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
      child: Row(children: [
        _buildTabItem(0, 'Informations'),
        _buildTabItem(1, 'Rendez-vous'),
        _buildTabItem(2, 'Consultations'),
      ]),
    );
  }

  Widget _buildTabItem(int index, String title) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: _currentIndex == index ? Colors.blue[700] : Colors.transparent, borderRadius: BorderRadius.circular(8)),
          child: Text(title, textAlign: TextAlign.center, style: TextStyle(color: _currentIndex == index ? Colors.white : Colors.black, fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_currentIndex) {
      case 0: return _buildInformationsTab();
      case 1: return _buildRendezVousTab();
      case 2: return _buildConsultationsTab();
      default: return Container();
    }
  }

  Widget _buildInformationsTab() {
    return ListView(padding: EdgeInsets.all(16), children: [
      _buildInfoCard('Informations Personnelles', [
        _buildInfoRow('Nom complet', widget.patient.fullName),
        _buildInfoRow('Âge', '${widget.patient.age} ans'),
        _buildInfoRow('Sexe', widget.patient.sexe),
        _buildInfoRow('Groupe sanguin', widget.patient.groupeSanguin),
      ]),
      SizedBox(height: 16),
      _buildInfoCard('Contact', [
        _buildInfoRow('Téléphone', widget.patient.telephone),
        _buildInfoRow('Email', widget.patient.email),
        _buildInfoRow('Adresse', widget.patient.adresse),
      ]),
      if (widget.patient.antecedentsMedicaux != null && widget.patient.antecedentsMedicaux!.isNotEmpty)
        _buildInfoCard('Antécédents Médicaux', [
          _buildInfoRow('Antécédents', widget.patient.antecedentsMedicaux!),
          if (widget.patient.allergies != null && widget.patient.allergies!.isNotEmpty) _buildInfoRow('Allergies', widget.patient.allergies!),
        ]),
    ]);
  }

  Widget _buildRendezVousTab() {
    return StreamBuilder<List<RendezVous>>(
      stream: _rendezVousStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
        final rendezVousList = snapshot.data ?? [];
        return rendezVousList.isEmpty
            ? Center(child: Text('Aucun rendez-vous planifié'))
            : ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: rendezVousList.length,
          itemBuilder: (context, index) {
            final rdv = rendezVousList[index];
            return Card(
              margin: EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Icon(Icons.calendar_today, color: Colors.blue),
                title: Text(rdv.type),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(DateFormat('dd/MM/yyyy à HH:mm').format(rdv.dateHeure)),
                  if (rdv.notes.isNotEmpty) Text('Notes: ${rdv.notes}'),
                ]),
                trailing: Chip(label: Text(rdv.statut, style: TextStyle(fontSize: 12, color: Colors.white)), backgroundColor: rdv.statut == 'planifié' ? Colors.orange : Colors.green),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildConsultationsTab() {
    return StreamBuilder<List<Consultation>>(
      stream: _consultationsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
        final consultationsList = snapshot.data ?? [];
        return consultationsList.isEmpty
            ? Center(child: Text('Aucune consultation enregistrée'))
            : ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: consultationsList.length,
          itemBuilder: (context, index) {
            final consultation = consultationsList[index];
            return Card(
              margin: EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Icon(Icons.medical_services, color: Colors.green),
                title: Text('Consultation du ${DateFormat('dd/MM/yyyy').format(consultation.date)}'),
                subtitle: Text('Motif: ${consultation.motif}'),
                trailing: IconButton(icon: Icon(Icons.visibility), onPressed: () => _voirConsultationDetail(consultation)),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(height: 12),
          ...children,
        ]),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 120, child: Text('$label:', style: TextStyle(fontWeight: FontWeight.w500))),
        Expanded(child: Text(value)),
      ]),
    );
  }

  Widget? _buildFloatingActionButton() {
    if (_currentIndex == 1) {
      return FloatingActionButton(onPressed: _creerRendezVous, child: Icon(Icons.add));
    } else if (_currentIndex == 2) {
      return FloatingActionButton(onPressed: _creerConsultation, child: Icon(Icons.note_add));
    }
    return null;
  }

  void _ouvrirMessagerie() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MessagerieMedecin(patient: widget.patient),
      ),
    );
  }

  void _creerRendezVous() {
    if (_medecin == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: Médecin non chargé')));
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => CreerRendezVousBottomSheet(
        patient: widget.patient,
        medecinName: _medecin!.fullName,
        onRendezVousCreated: (nouveauRendezVous) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Rendez-vous créé avec succès - Le patient a été notifié')));
        },
      ),
    );
  }

  void _creerConsultation() {
    if (_medecin == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: Médecin non chargé')));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConsultationScreen(
          patient: widget.patient,
          medecinName: _medecin!.fullName,
          onConsultationCreated: (nouvelleConsultation) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Consultation créée avec succès - Le patient a été notifié')));
          },
        ),
      ),
    );
  }

  void _voirConsultationDetail(Consultation consultation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Consultation du ${DateFormat('dd/MM/yyyy').format(consultation.date)}'),
        content: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            _buildInfoRow('Motif', consultation.motif),
            _buildInfoRow('Diagnostic', consultation.diagnostic),
            _buildInfoRow('Prescription', consultation.prescription),
            _buildInfoRow('Notes', consultation.notes),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Fermer'))],
      ),
    );
  }
}

// COMPOSANTS CRÉATION RENDEZ-VOUS ET CONSULTATION (inchangés)
class CreerRendezVousBottomSheet extends StatefulWidget {
  final Patient patient;
  final String medecinName;
  final Function(RendezVous) onRendezVousCreated;

  const CreerRendezVousBottomSheet({Key? key, required this.patient, required this.medecinName, required this.onRendezVousCreated}) : super(key: key);

  @override
  State<CreerRendezVousBottomSheet> createState() => _CreerRendezVousBottomSheetState();
}

class _CreerRendezVousBottomSheetState extends State<CreerRendezVousBottomSheet> {
  final FirestoreService _firestoreService = FirestoreService();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _type = 'Consultation';
  final TextEditingController _notesController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Créer rendez-vous pour ${widget.patient.fullName}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 16),
        ListTile(leading: Icon(Icons.calendar_today), title: Text('Date'), subtitle: Text(DateFormat('dd/MM/yyyy').format(_selectedDate)), onTap: _selectDate),
        ListTile(leading: Icon(Icons.access_time), title: Text('Heure'), subtitle: Text(_selectedTime.format(context)), onTap: _selectTime),
        DropdownButtonFormField(
          initialValue: _type,
          items: ['Consultation', 'Suivi', 'Urgence', 'Contrôle'].map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
          onChanged: (value) => setState(() => _type = value!),
          decoration: InputDecoration(labelText: 'Type de rendez-vous'),
        ),
        SizedBox(height: 16),
        TextField(controller: _notesController, decoration: InputDecoration(labelText: 'Notes', border: OutlineInputBorder()), maxLines: 3),
        SizedBox(height: 20),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: Text('Annuler'))),
          SizedBox(width: 16),
          Expanded(child: ElevatedButton(onPressed: _creerRendezVous, child: Text('Créer'))),
        ]),
      ]),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime.now(), lastDate: DateTime(2100));
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(context: context, initialTime: _selectedTime);
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _creerRendezVous() async {
    try {
      final dateHeure = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, _selectedTime.hour, _selectedTime.minute);
      final nouveauRendezVous = RendezVous(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        patientId: widget.patient.uid,
        dateHeure: dateHeure,
        type: _type,
        notes: _notesController.text,
        statut: 'planifié',
      );
      await _firestoreService.createRendezVous(nouveauRendezVous, widget.patient.fullName, widget.medecinName);
      widget.onRendezVousCreated(nouveauRendezVous);
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
  }
}

class ConsultationScreen extends StatefulWidget {
  final Patient patient;
  final String medecinName;
  final Function(Consultation) onConsultationCreated;

  const ConsultationScreen({Key? key, required this.patient, required this.medecinName, required this.onConsultationCreated}) : super(key: key);

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _motifController = TextEditingController();
  final TextEditingController _diagnosticController = TextEditingController();
  final TextEditingController _prescriptionController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Nouvelle consultation - ${widget.patient.fullName}')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView(children: [
          TextFormField(controller: _motifController, decoration: InputDecoration(labelText: 'Motif de la consultation', border: OutlineInputBorder()), maxLines: 3),
          SizedBox(height: 16),
          TextFormField(controller: _diagnosticController, decoration: InputDecoration(labelText: 'Diagnostic', border: OutlineInputBorder()), maxLines: 4),
          SizedBox(height: 16),
          TextFormField(controller: _prescriptionController, decoration: InputDecoration(labelText: 'Prescription', border: OutlineInputBorder()), maxLines: 4),
          SizedBox(height: 16),
          TextFormField(controller: _notesController, decoration: InputDecoration(labelText: 'Notes supplémentaires', border: OutlineInputBorder()), maxLines: 3),
          SizedBox(height: 30),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: Text('Annuler'))),
            SizedBox(width: 16),
            Expanded(child: ElevatedButton(onPressed: _creerConsultation, child: Text('Sauvegarder'))),
          ]),
        ]),
      ),
    );
  }

  Future<void> _creerConsultation() async {
    try {
      final nouvelleConsultation = Consultation(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        patientId: widget.patient.uid,
        date: DateTime.now(),
        motif: _motifController.text,
        diagnostic: _diagnosticController.text,
        prescription: _prescriptionController.text,
        notes: _notesController.text,
      );
      await _firestoreService.createConsultation(nouvelleConsultation, widget.patient.fullName, widget.medecinName);
      widget.onConsultationCreated(nouvelleConsultation);
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
  }
}

// PAGES VIDEES POUR COMPLÉTUDE
class AppointmentsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Gestion des Rendez-vous - Page en développement'));
  }
}

class MedicalRecordsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Dossiers Médicaux - Page en développement'));
  }
}

class PrescriptionsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Gestion des Ordonnances - Page en développement'));
  }
}