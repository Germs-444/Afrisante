import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

//import 'MessageBulle.dart';
import 'SERVICE MESSAGERIE.dart';
import 'UserMedecin.dart';

class MessagerieMedecin extends StatefulWidget {
  final Patient? patient;

  const MessagerieMedecin({Key? key, this.patient}) : super(key: key);

  @override
  State<MessagerieMedecin> createState() => _MessagerieMedecinState();
}

class _MessagerieMedecinState extends State<MessagerieMedecin> {
  final MessagerieService _messagerieService = MessagerieService();
  final TextEditingController _messageController = TextEditingController();
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  Medecin? _medecin;
  String? _conversationId;
  bool _isMounted = false; // AJOUT: Variable pour suivre l'état du widget

  @override
  void initState() {
    super.initState();
    _isMounted = true; // Le widget est monté
    _loadMedecinData();
    _initialiserConversation();
  }

  @override
  void dispose() {
    _isMounted = false; // Le widget est démonté
    _messageController.dispose();
    super.dispose();
  }

  // MÉTHODE SÉCURISÉE PUTR setState
  void _safeSetState(VoidCallback callback) {
    if (_isMounted) {
      setState(callback);
    }
  }

  Future<void> _loadMedecinData() async {
    if (_currentUser == null) return;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('medecins')
          .doc(_currentUser.uid)
          .get();

      // VÉRIFIER SI LE WIDGET EST TOUJOURS MONTÉ AVANT setState
      if (_isMounted && snapshot.exists) {
        _safeSetState(() {
          _medecin = Medecin.fromFirestore(snapshot.data() as Map<String, dynamic>, snapshot.id);
        });
      }
    } catch (e) {
      print('Erreur chargement médecin: $e');
    }
  }

  Future<void> _initialiserConversation() async {
    if (_currentUser == null || _medecin == null || widget.patient == null) return;

    try {
      _conversationId = await _messagerieService.creerOuRecupererConversation(
        widget.patient!.uid,
        _currentUser.uid,
        isPatient: false,
      );

      // Marquer les messages comme lus
      if (_conversationId != null && _isMounted) {
        await _messagerieService.marquerMessagesCommeLus(_conversationId!, _currentUser.uid);
      }

      // VÉRIFIER SI LE WIDGET EST TOUJOURS MONTÉ AVANT setState
      if (_isMounted) {
        _safeSetState(() {});
      }
    } catch (e) {
      print('Erreur initialisation conversation: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.patient != null
            ? 'Messagerie - ${widget.patient!.fullName}'
            : 'Messagerie'),
      ),
      body: _conversationId == null
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _messagerieService.getMessages(_conversationId!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Erreur de chargement des messages'));
                }

                final messages = snapshot.data?.docs ?? [];

                return ListView.builder(
                  reverse: true,
                  padding: EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    //final message = messages[index];
                    //final data = message.data() as Map<String, dynamic>;
                  //  final isMe = data['expediteurId'] == _currentUser?.uid;

                    //final timestamp = data['timestamp'] as Timestamp?;
                    return null;

                    // return MessageBubble(
                    //   key: Key(message.id),
                    //   message: data['message'] ?? '',
                    //   isMe: isMe,
                    //   timestamp: timestamp ?? Timestamp.now(),
                    //   lu: data['lu'] ?? false,
                    // );
                  },
                );
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            offset: Offset(0, -2),
            blurRadius: 4,
            color: Colors.black.withValues(alpha: 0.1),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Tapez votre message...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          SizedBox(width: 8),
          IconButton(
            icon: Icon(Icons.send, color: Colors.blue),
            onPressed: _envoyerMessage,
          ),
        ],
      ),
    );
  }

  void _envoyerMessage() async {
    if (_messageController.text.trim().isEmpty ||
        _conversationId == null ||
        _currentUser == null ||
        widget.patient == null) return;

    try {
      await _messagerieService.envoyerMessage(
        conversationId: _conversationId!,
        expediteurId: _currentUser.uid,
        destinataireId: widget.patient!.uid,
        message: _messageController.text.trim(),
        isPatientExpediteur: false,
      );

      _messageController.clear();
    } catch (e) {
      print('Erreur envoi message: $e');
    }
  }
}