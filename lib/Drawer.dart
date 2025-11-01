

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// On change le nom pour être plus clair
class AppDrawer extends StatelessWidget {
  // On définit des paramètres pour que la page parente (PageUser)
  // puisse nous donner les actions à exécuter quand on clique.
  final VoidCallback onLogout;
  final VoidCallback onNavigateToProfile;
  final VoidCallback onNavigateToPublication;
  // Ajoutez d'autres VoidCallback ici pour les autres liens (dossier médical, etc.)

  const AppDrawer({
    super.key,
    required this.onLogout,
    required this.onNavigateToProfile,
    required this.onNavigateToPublication,
  });

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Drawer(
      child: Column(
        children: [
          // En-tête du drawer
          StreamBuilder<DocumentSnapshot>(
            stream: (userId == null)
                ? null // Ne rien faire si l'utilisateur n'est pas connecté
                : FirebaseFirestore.instance.collection('patients').doc(userId).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildDrawerHeader(context, "Chargement...", "", isLoading: true);
              }
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return _buildDrawerHeader(context, "Patient", "Non connecté");
              }

              final userData = snapshot.data!.data() as Map<String, dynamic>;
              final prenom = userData['prenom'] as String? ?? '';
              final nom = userData['nom'] as String? ?? '';
              final nomComplet = "$prenom $nom".trim();
              final email = userData['email'] as String? ?? '';

              return _buildDrawerHeader(context, nomComplet, email);
            },
          ),

          // Liste des options du menu
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  icon: Icons.dashboard,
                  title: 'Tableau de bord',
                  onTap: () {
                    // L'action la plus simple est de juste fermer le drawer
                    // car l'utilisateur est déjà sur le tableau de bord.
                    Navigator.pop(context);
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.person,
                  title: "Profil",
                  // On appelle la fonction qui a été passée en paramètre
                  onTap: onNavigateToProfile,
                ),
                _buildDrawerItem(
                  icon: Icons.public,
                  title: 'Publication',
                  onTap: onNavigateToPublication,
                ),
                // Ajoutez les autres items ici...
                // _buildDrawerItem(icon: Icons.medical_services, title: 'Dossier Médical', onTap: onNavigateToDossier),

                const Divider(),
                _buildDrawerItem(
                  icon: Icons.logout,
                  title: 'Déconnexion',
                  color: Colors.red,
                  // On appelle la fonction de déconnexion passée en paramètre
                  onTap: onLogout,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget pour construire l'en-tête
  Widget _buildDrawerHeader(BuildContext context, String name, String email, {bool isLoading = false}) {
    return UserAccountsDrawerHeader(
      accountName: Text(name),
      accountEmail: Text(email),
      currentAccountPicture: CircleAvatar(
        backgroundColor: Colors.white,
        child: isLoading
            ? const CircularProgressIndicator()
            : Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'P',
          style: const TextStyle(fontSize: 40.0, color: Colors.blue),
        ),
      ),
      decoration: const BoxDecoration(
        color: Colors.blue,
      ),
    );
  }

  // Widget pour construire un élément de la liste
  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color)),
      onTap: onTap,
    );
  }
}
