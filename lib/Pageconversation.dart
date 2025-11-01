import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

//import 'MessageBulle.dart';
import 'SERVICE MESSAGERIE.dart';

class ConversationPage extends StatefulWidget {
  final String expediteurId;
  final String destinataireId;
  final String destinataireNom;

  const ConversationPage({
    Key? key, // Ajout de Key
    required this.expediteurId,
    required this.destinataireId,
    required this.destinataireNom,
  }) : super(key: key); // Appel au super constructeur

  @override
  ConversationPageState createState() => ConversationPageState(); // Correction du nom
}

class ConversationPageState extends State<ConversationPage> { // Correction du nom
  final TextEditingController _messageController = TextEditingController();
  final MessagerieService _messagerieService = MessagerieService();

  @override
  void initState() {
    super.initState();
    _marquerMessagesCommeLus();
    _messagerieService.marquerCommeLus(widget.expediteurId, widget.destinataireId);
  }

  void _marquerMessagesCommeLus() async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('messages')
          .where('expeditionId', isEqualTo: widget.expediteurId)
          .where('senderId', isNotEqualTo: widget.destinataireId)
          .where('lu', isEqualTo: false)
          .get();

      final batch = FirebaseFirestore.instance.batch();
      for (var doc in querySnapshot.docs) {
        batch.update(doc.reference, {'lu': true});
      }
      await batch.commit();

      await FirebaseFirestore.instance
          .collection('conversations')
          .doc(widget.expediteurId)
          .update({'lu': true});
    } catch (e) {
      print('Erreur marquage messages lus: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.destinataireNom),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _messagerieService.getConversations(widget.expediteurId, widget.destinataireId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Erreur: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text('Aucun message'));
                }

                final messages = snapshot.data!.docs;

                return ListView.builder(
                  key: Key('messages_list_${messages.length}'), // Clé stable
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final data = message.data() as Map<String, dynamic>;

                    if (data['expediteurId'] == null) {
                      return SizedBox.shrink();
                    }
                    return null;

                    //final isMe = data['expediteurId'] == widget.expediteurId;

                    // return MessageBubble(
                    //   key: Key('message_${message.id}'), // Clé unique pour chaque message
                    //   message: data['message'] ?? data['texte'] ?? '',
                    //   isMe: isMe,
                    //   timestamp: data['timestamp'],
                    //   lu: data['lu'] ?? false,
                    // );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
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
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: _envoyerMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _envoyerMessage() async {
    final messageText = _messageController.text.trim();
    if (messageText.isEmpty) return;

    try {
      await FirebaseFirestore.instance.collection('messages').add({
        'expediteurId': widget.expediteurId,
        'destinataireId': widget.destinataireId,
        'message': messageText,
        'timestamp': FieldValue.serverTimestamp(),
        'lu': false,
      });

      _messageController.clear();
    } on Exception catch (e) { // Correction du mot-clé catch
      print('Erreur envoi message: $e');
    }
  }
}