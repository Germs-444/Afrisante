// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
//
// class MessageBubble extends StatelessWidget {
//   final String message;
//   final bool isMe;
//   final Timestamp timestamp;
//   final bool lu;
//
//   const MessageBubble({
//     Key? key,
//     required this.message,
//     required this.isMe,
//     required this.timestamp, required this.lu,
//   }) :super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Align(
//       alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
//       child: Card(
//         elevation: 2,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.only(
//             topLeft: const Radius.circular(12),
//             topRight: const Radius.circular(12),
//             bottomLeft: isMe ? const Radius.circular(12) : const Radius.circular(0),
//             bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(12),
//           ),
//         ),
//         color: isMe ? Colors.deepPurple[100] : Colors.grey[300],
//         margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
//         child: Padding(
//             padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
//             child: Column( // On utilise une colonne pour le contenu principal
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//               Text(
//               message,
//               style: const TextStyle(fontSize: 16),
//             ),
//             const SizedBox(height: 5),
//             Row( // On utilise une Row en bas pour l'heure et l'icône
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                 // Affiche l'heure
//                 if (timestamp != null)
//             Text(
//             DateFormat('HH:mm').format(timestamp!.toDate()),
//         style: TextStyle(
//           color: Colors.grey[600],
//           fontSize: 12,
//         ),
//       ),
//
//                   // Espace entre l'heure et l'icône
//                   const SizedBox(width: 8),
//
//                   // ▼▼▼ AJOUT DE LA LOGIQUE DE L'ICÔNE ICI ▼▼▼
//                   // Affiche l'icône de statut SEULEMENT SI le message est de moi (isMe)
//                   if (isMe)
//                     Icon(
//                       Icons.check, // ou Icons.done_all pour le double check
//                       size: 16.0,
//                       // La couleur change en fonction du statut 'lu'
//                       color: lu ? Colors.blue : Colors.red, // Bleu si lu, Rouge sinon
//                     ),
//                 ],
//         ),
//       ],
//             ))));
//   }
// }