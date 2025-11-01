import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'Pageconversation.dart';
import 'SERVICE MESSAGERIE.dart';
import 'dart:async';

class MessageriePatientPage extends StatefulWidget {
  @override
  State<MessageriePatientPage> createState() => _MessageriePatientPageState();
}

class _MessageriePatientPageState extends State<MessageriePatientPage> {
  final String userId = FirebaseAuth.instance.currentUser!.uid;
  StreamSubscription? _messageSubscription;
  final MessagerieService _messagerieService = MessagerieService();

  @override
  void initState() {
    super.initState();
    _ecouterMessagesRecus();
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    super.dispose();
  }

  void _ecouterMessagesRecus() {
    _messageSubscription = _messagerieService
        .getListeConversations(userId)
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.modified && mounted) {
          final data = change.doc.data() as Map<String, dynamic>?;
          if (data != null) {
            final estNonLu = (data['lu'] == false && data['dernierMessageSender'] == 'medecin');
            if (estNonLu) {
              final medecinNom = data['medecinNom'] ?? 'Votre médecin';
              final contenu = data['dernierMessage'] ?? '...';
              _afficherNotificationMessage(medecinNom, contenu);
            }
          }
        }
      }
    }, onError: (error) {
      print('❌ Erreur écoute messages: $error');
    });
  }

  void _afficherNotificationMessage(String medecinNom, String contenu) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Nouveau message de Dr. $medecinNom",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(contenu, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
        backgroundColor: Colors.deepPurple,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'VOIR',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  Future<void> _marquerConversationCommeLue(String conversationId) async {
    try {
      await _messagerieService.marquerMessagesCommeLus(conversationId, userId);
    } catch (e) {
      print('❌ Erreur marquage conversation lue: $e');
    }
  }

  // Méthode pour supprimer une conversation
  Future<void> _supprimerConversation(String conversationId, String medecinNom) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer la conversation'),
        content: Text('Voulez-vous vraiment supprimer la conversation avec Dr. $medecinNom ? Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _messagerieService.supprimerConversation(conversationId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Conversation supprimée'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur suppression conversation: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Méthode pour archiver une conversation
  Future<void> _archiverConversation(String conversationId, String medecinNom) async {
    try {
      await _messagerieService.archiverConversation(conversationId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Conversation archivée'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'archivage'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Messagerie'),
        backgroundColor: Colors.deepPurple,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              // Option pour filtrer les conversations
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'toutes', child: Text('Toutes les conversations')),
              PopupMenuItem(value: 'non_lues', child: Text('Non lues')),
              PopupMenuItem(value: 'archivees', child: Text('Archivées')),
            ],
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _messagerieService.getListeConversations(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Erreur de chargement'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Aucune conversation',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final conversations = snapshot.data!.docs;

          return ListView.builder(
            itemCount: conversations.length,
            itemBuilder: (context, index) {
              final conversation = conversations[index];
              final data = conversation.data() as Map<String, dynamic>;
              final conversationId = conversation.id;

              // Vérifier si la conversation est non lue
              final estNonLu = data['lu'] == false && data['dernierMessageSender'] == 'medecin';

              // Récupérer l'ID du médecin
              final String medecinId = data['medecinId'] ?? '';
              final String medecinNom = data['medecinNom'] ?? 'Médecin';
              final String dernierMessage = data['dernierMessage'] ?? 'Aucun message';
              final Timestamp? dernierMessageTime = data['dernierMessageTime'] as Timestamp?;
              final String statut = data['statut'] ?? 'active';

              String heureMessage = '';
              if (dernierMessageTime != null) {
                heureMessage = DateFormat('HH:mm').format(dernierMessageTime.toDate());
              }

              // Ne pas afficher les conversations archivées dans la liste principale
              if (statut == 'archivee') {
                return SizedBox.shrink();
              }

              return Container(
                margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: estNonLu ? Colors.deepPurple.withValues(alpha:0.1) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.2),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Dismissible(
                  key: Key(conversationId),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: EdgeInsets.only(right: 20),
                    child: Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (direction) async {
                    return await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text('Archiver la conversation'),
                        content: Text('Voulez-vous archiver la conversation avec Dr. $medecinNom ?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: Text('Annuler'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: Text('Archiver'),
                          ),
                        ],
                      ),
                    );
                  },
                  onDismissed: (direction) {
                    _archiverConversation(conversationId, medecinNom);
                  },
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepPurple,
                      child: Icon(Icons.medical_services, color: Colors.white),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Dr. $medecinNom',
                            style: TextStyle(
                              fontWeight: estNonLu ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                        if (estNonLu)
                          Container(
                            padding: EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Nouveau',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dernierMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: estNonLu ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        if (dernierMessageTime != null)
                          Text(
                            'à $heureMessage',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert),
                      onSelected: (value) {
                        switch (value) {
                          case 'ouvrir':
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ConversationPage(
                                  expediteurId: userId,
                                  destinataireId: medecinId,
                                  destinataireNom: 'Dr. $medecinNom',
                                ),
                              ),
                            );
                            break;
                          case 'archiver':
                            _archiverConversation(conversationId, medecinNom);
                            break;
                          case 'supprimer':
                            _supprimerConversation(conversationId, medecinNom);
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(value: 'ouvrir', child: Text('Ouvrir')),
                        PopupMenuItem(value: 'archiver', child: Text('Archiver')),
                        PopupMenuItem(
                          value: 'supprimer',
                          child: Text('Supprimer', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                    onTap: () async {
                      // Marquer comme lu avant d'ouvrir
                      if (estNonLu) {
                        await _marquerConversationCommeLue(conversationId);
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ConversationPage(
                            expediteurId: userId,
                            destinataireId: medecinId,
                            destinataireNom: 'Dr. $medecinNom',
                          ),
                        ),
                      );
                    },
                    onLongPress: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              leading: Icon(Icons.chat),
                              title: Text('Ouvrir la conversation'),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ConversationPage(
                                      expediteurId: userId,
                                      destinataireId: medecinId,
                                      destinataireNom: 'Dr. $medecinNom',
                                    ),
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              leading: Icon(Icons.archive),
                              title: Text('Archiver'),
                              onTap: () {
                                Navigator.pop(context);
                                _archiverConversation(conversationId, medecinNom);
                              },
                            ),
                            ListTile(
                              leading: Icon(Icons.delete, color: Colors.red),
                              title: Text('Supprimer', style: TextStyle(color: Colors.red)),
                              onTap: () {
                                Navigator.pop(context);
                                _supprimerConversation(conversationId, medecinNom);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}