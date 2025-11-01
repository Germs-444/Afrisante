import 'package:afrisante/PublicationPage.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
//import 'dart:ui';
import 'Pageconversation.dart';
import 'messageriePatient.dart';

class PageUser extends StatefulWidget {
  const PageUser({super.key});

  @override
  State<PageUser> createState() => _PageUserState();
}

class _PageUserState extends State<PageUser> {
  final Stream<QuerySnapshot> _currentMedecinsStream =
  FirebaseFirestore.instance.collection('medecins').snapshots();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Tableau de bord'),
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        actions: [
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('conversations')
                .where('participants', arrayContains: userId)
                .where('dernierMessageSender', isEqualTo: 'medecin')
                .where('lu', isEqualTo: false)
                .snapshots(),
            builder: (context, snapshot) {
              final unreadCount = snapshot.data?.docs.length ?? 0;
              return IconButton(
                icon: Badge(
                  label: Text(unreadCount.toString()),
                  isLabelVisible: unreadCount > 0,
                  child: const Icon(Icons.message),
                ),
                tooltip: "Messagerie",
                onPressed: () {
                  _ouvrirMessagerie(context);
                },
              );
            },
          ),

        ],
      ),


      drawer: _buildDrawer(context),
      body: userId == null
          ? const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            "Utilisateur non connecté. Veuillez vous connecter pour accéder à votre tableau de bord.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
        ),
      )
          : StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('patients')
            .doc(userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  "Erreur lors du chargement des données de l'utilisateur: ${snapshot.error}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.red),
                ),
              ),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data == null ||
              !snapshot.data!.exists) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  "Aucune donnée de profil trouvée pour cet utilisateur.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            );
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>?;

          if (userData == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  "Format de données utilisateur incorrect.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            );
          }

          final prenom = userData['prenom'] as String? ?? '';
          final nom = userData['nom'] as String? ?? '';
          final nomComplet = "$prenom $nom".trim();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SECTION BONJOUR
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    nomComplet.isNotEmpty ? "Hello $nomComplet" : "Hello",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                const SizedBox(height: 8),

                // Section Analyse des Symptômes
                _buildAnalyseSymptomesSection(context),

                const SizedBox(height: 20),

                // Section Médecins Disponibles
                _buildMedecinsSection(context),

                // const SizedBox(height: 20),
                //
                // // Cartes existantes
                // buildCard(
                //   context,
                //   Icons.calendar_today,
                //   "Prochain rendez-vous",
                //   "Aucun rendez-vous programmé",
                //       () async {
                //     ScaffoldMessenger.of(context).showSnackBar(
                //       const SnackBar(
                //           content: Text('Navigation vers les rendez-vous...')),
                //     );
                //   },
                // ),
                //
                // buildCard(
                //   context,
                //   Icons.medical_services,
                //   "Médecin assigné",
                //   "Aucun médecin assigné",
                //       () {
                //     ScaffoldMessenger.of(context).showSnackBar(
                //       const SnackBar(
                //           content: Text('Affichage des infos du médecin...')),
                //     );
                //   },
                // ),

                // buildCard(
                //   context,
                //   Icons.history,
                //   "Historique médical",
                //   "Consulter votre historique",
                //       () {
                //     ScaffoldMessenger.of(context).showSnackBar(
                //       const SnackBar(
                //           content: Text('Navigation vers l\'historique médical...')),
                //     );
                //   },
          //);
            ],
            ),
          );
        },
      ),
    );
  }



  // ÉLÉMENT DU MENU LATÉRAL
  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
    int? badgeCount,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: color ?? Colors.deepPurple,
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: color ?? Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (badgeCount != null && badgeCount > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badgeCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
      onTap: onTap,
    );
  }

  // MÉTHODES POUR LES ACTIONS DU MENU
  void _ouvrirDossierMedical(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture du dossier médical...')),
    );
    // Navigator.push(context, MaterialPageRoute(builder: (context) => DossierMedicalPage()));
  }

  void _ouvrirRendezVous(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture des rendez-vous...')),
    );
    // Navigator.push(context, MaterialPageRoute(builder: (context) => RendezVousPage()));
  }

  void _ouvrirHistoriqueMedical(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture de l\'historique médical...')),
    );
    // Navigator.push(context, MaterialPageRoute(builder: (context) => HistoriqueMedicalPage()));
  }

  void _ouvrirListeMedecins(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture de la liste des médecins...')),
    );
    // Navigator.push(context, MaterialPageRoute(builder: (context) => ListeMedecinsPage()));
  }

  void _ouvrirNotifications(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture des notifications...')),
    );
    // Navigator.push(context, MaterialPageRoute(builder: (context) => NotificationsPage()));
  }

  void _ouvrirParametres(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture des paramètres...')),
    );
    // Navigator.push(context, MaterialPageRoute(builder: (context) => ParametresPage()));
  }

  void _ouvrirAide(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture de l\'aide...')),
    );
    // Navigator.push(context, MaterialPageRoute(builder: (context) => AidePage()));
  }

  void _ouvrirAPropos(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('À propos'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Application Médicale'),
            SizedBox(height: 8),
            Text('Version 1.0.0'),
            Text('Développé pour la gestion médicale'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
              // Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
            child: const Text('Déconnexion', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // COMPTEUR DE MESSAGES NON LUS (exemple)
  int _getUnreadMessagesCount() {
    // Vous pouvez implémenter la logique réelle ici
    return 0;
  }

  // Section Analyse des Symptômes Intello
  Widget _buildAnalyseSymptomesSection(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(Icons.health_and_safety,
                    color: Colors.deepPurple[400], size: 15),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text(
                    "Analyse de Symptômes Intelligente",
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              "Décrivez vos symptômes et trouvez le médecin spécialiste adapté",
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton.icon(
                onPressed: () {
                  _ouvrirAnalyseSymptomes(context);
                },
                icon: const Icon(Icons.search, size: 18),
                label: const Text(
                  "Analyser mes symptômes",
                  style: TextStyle(fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }



  // Section Médecins Disponibles - VERSION AVEC EFFETS VISUELS
  Widget _buildMedecinsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // EN-TÊTE AVEC INDICATEUR
        Row(
          children: [
            const Text(
              "Médecins Disponibles",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(width: 8),
            StreamBuilder<QuerySnapshot>(
              stream: _currentMedecinsStream,
              builder: (context, snapshot) {
                final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.withValues(alpha:0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$count disponible${count > 1 ? 's' : ''}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.deepPurple,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ],
        ),

        const SizedBox(height: 6),
        const Text(
          "Faites défiler pour voir tous les médecins",
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 16),

        // LISTE HORIZONTALE DES MÉDECINS
        StreamBuilder<QuerySnapshot>(
          stream: _currentMedecinsStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingCircles();
            }

            if (snapshot.hasError) {
              return _buildErrorState();
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return _buildEmptyState();
            }

            final medecins = snapshot.data!.docs;

            return Column(
              children: [
                SizedBox(
                  height: 200, // Un peu plus haut pour mieux voir
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: medecins.length,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemBuilder: (context, index) {
                      final medecin = medecins[index];
                      final data = medecin.data() as Map<String, dynamic>;

                      final prenom = data['prenom'] ?? '';
                      final nom = data['nom'] ?? '';
                      final nomComplet = '$prenom $nom'.trim();
                      final specialite = data['specialite'] ?? 'Médecine générale';
                      final profileImageUrl = data['profileImageUrl'] ?? '';
                      final telephone = data['telephone'] ?? '';

                      return _buildMedecinCircle(
                        context: context,
                        medecinId: medecin.id,
                        data: data,
                        nomComplet: nomComplet,
                        specialite: specialite,
                        profileImageUrl: profileImageUrl,
                        telephone: telephone,
                      );
                    },
                  ),
                ),

                // INDICATEUR DE DÉFILEMENT
                const SizedBox(height: 8),
                Container(
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.withValues(alpha:0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

// CERCLE INDIVIDUEL DU MÉDECIN
  Widget _buildMedecinCircle({
    required BuildContext context,
    required String medecinId,
    required Map<String, dynamic> data,
    required String nomComplet,
    required String specialite,
    required String profileImageUrl,
    required String telephone,
  }) {
    return Container(
      width: 150,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          // CERCLE AVEC EFFET AU SURVOL
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                _showMedecinDetails(context, data, nomComplet, medecinId);
              },
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // CERCLE DE FOND ANIMÉ
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.deepPurple.withValues(alpha:0.1),
                          Colors.deepPurple.withValues(alpha:0.05),
                        ],
                      ),
                    ),
                  ),

                  // PHOTO DU MÉDECIN
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.deepPurple,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.deepPurple.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: profileImageUrl.isNotEmpty
                          ? Image.network(
                        profileImageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildDefaultMedecinAvatar(nomComplet);
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return _buildDefaultMedecinAvatar(nomComplet);
                        },
                      )
                          : _buildDefaultMedecinAvatar(nomComplet),
                    ),
                  ),

                  // OVERLAY AU SURVOL
                  Positioned.fill(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(50),
                        onTap: () {
                          _showMedecinDetails(context, data, nomComplet, medecinId);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.transparent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // INFOS DU MÉDECIN
          Column(
            children: [
              // NOM
              Text(
                'Dr. ${_truncateName(nomComplet)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 2),

              // SPÉCIALITÉ
              Text(
                _truncateSpecialite(specialite),
                style: TextStyle(
                  color: Colors.deepPurple[600],
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 6),

              // BOUTONS D'ACTION COMPACTS
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // BOUTON MESSAGE
                  _buildActionButton(
                    icon: Icons.message,
                    color: Colors.green,
                    tooltip: "Message",
                    onPressed: () {
                      _envoyerMessageMedecin(context, medecinId, nomComplet);
                    },
                  ),

                  const SizedBox(width: 8),

                  // BOUTON AJOUTER
                  _buildActionButton(
                    icon: Icons.person_add,
                    color: Colors.blue,
                    tooltip: "Choisir",
                    onPressed: () {
                      _choisirMedecin(context, medecinId, nomComplet);
                    },
                  ),

                  const SizedBox(width: 8),

                  // BOUTON INFO
                  _buildActionButton(
                    icon: Icons.info_outline,
                    color: Colors.orange,
                    tooltip: "Détails",
                    onPressed: () {
                      _showMedecinDetails(context, data, nomComplet, medecinId);
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

// BOUTON D'ACTION STYLISÉ
  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: color.withValues(alpha:0.1),
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha:0.1)),
        ),
        child: IconButton(
          icon: Icon(icon, size: 14, color: color),
          onPressed: onPressed,
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }

// AVATAR PAR DÉFAUT POUR LES MÉDECINS
  Widget _buildDefaultMedecinAvatar(String nomComplet) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.deepPurple[100],
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.deepPurple.shade100,
            Colors.purple.shade100,
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.medical_services,
            color: Colors.deepPurple,
            size: 40,
          ),
          if (nomComplet.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              nomComplet.split(' ').first[0].toUpperCase(),
              style: TextStyle(
                color: Colors.deepPurple,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

// TRONQUER LE NOM SI TROP LONG
  String _truncateName(String nomComplet) {
    if (nomComplet.length <= 12) return nomComplet;
    return '${nomComplet.substring(0, 10)}...';
  }

// TRONQUER LA SPÉCIALITÉ SI TROP LONGUE
  String _truncateSpecialite(String specialite) {
    if (specialite.length <= 15) return specialite;
    return '${specialite.substring(0, 13)}...';
  }

// ÉTATS DE CHARGEMENT ET D'ERREUR
  Widget _buildLoadingCircles() {
    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        itemBuilder: (context, index) {
          return Container(
            width: 140,
            margin: const EdgeInsets.only(right: 16),
            child: Column(
              children: [
                // CERCLE DE CHARGEMENT
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[300],
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 80,
                  height: 12,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 4),
                Container(
                  width: 60,
                  height: 10,
                  color: Colors.grey[200],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorState() {
    return SizedBox(
      height: 150,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 40),
            const SizedBox(height: 8),
            const Text(
              "Erreur de chargement",
              style: TextStyle(color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SizedBox(
      height: 150,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.medical_services, color: Colors.grey, size: 40),
            const SizedBox(height: 8),
            const Text(
              "Aucun médecin disponible",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // ANALYSE DE SYMPTÔMES INTELLIGENTE
  void _ouvrirAnalyseSymptomes(BuildContext context) {
    final TextEditingController _symptomesController = TextEditingController();
    final List<String> _symptomesSuggere = [
      'fièvre', 'toux', 'maux de tête', 'nausées', 'fatigue',
      'douleur thoracique', 'essoufflement', 'vertiges', 'douleur abdominale',
      'douleur articulaire', 'éruption cutanée', 'troubles digestifs'
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.health_and_safety, color: Colors.deepPurple),
                SizedBox(width: 8),
                Text(
                  "Analyseur Symptômes",
                  style: TextStyle(
                    fontWeight: FontWeight.w300,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    "Décrivez vos symptômes en détail :",
                    style: TextStyle(fontWeight: FontWeight.w300),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _symptomesController,
                    decoration: const InputDecoration(
                      hintText: "Ex: Fièvre depuis 2 jours, maux de tête, fatigue...",
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    maxLines: 4,
                  ),

                  const SizedBox(height: 16),

                  // SYMPTÔMES SUGGÉRÉS
                  const Text(
                    "Symptômes courants :",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 0,
                    runSpacing: 0,
                    children: _symptomesSuggere.map((symptome) {
                      return FilterChip(
                        label: Text(symptome),
                        selected: _symptomesController.text.toLowerCase().contains(symptome.toLowerCase()),
                        onSelected: (selected) {
                          String nouveauTexte = _symptomesController.text;
                          if (selected) {
                            if (nouveauTexte.isNotEmpty) nouveauTexte += ', ';
                            nouveauTexte += symptome;
                          } else {
                            nouveauTexte = nouveauTexte.replaceAll(symptome, '').replaceAll(', ,', ',').trim();
                            if (nouveauTexte.endsWith(',')) {
                              nouveauTexte = nouveauTexte.substring(0, nouveauTexte.length - 1);
                            }
                          }
                          _symptomesController.text = nouveauTexte;
                          setState(() {});
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),
                  const Text(
                    "L'analyse vous proposera automatiquement les médecins spécialistes adaptés à vos symptômes.",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Annuler"),
              ),
              ElevatedButton(
                onPressed: () {
                  final symptomes = _symptomesController.text.trim();
                  if (symptomes.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Veuillez décrire vos symptômes")),
                    );
                    return;
                  }
                  Navigator.pop(context);
                  _analyserEtProposerMedecins(context, symptomes);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Analyser et Trouver"),
              ),
            ],
          );
        },
      ),
    );

  }

  // ... CONTINUEZ AVEC TOUTES VOS AUTRES MÉTHODES EXISTANTES ...
  // (toutes les autres méthodes restent inchangées)

  void _analyserEtProposerMedecins(BuildContext context, String symptomes) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        Future.delayed(const Duration(milliseconds: 100), () {
          _lancerAnalyseAvecGestionErreur(dialogContext, symptomes);
        });

        return const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Analyse de vos symptômes en cours...'),
            ],
          ),
        );
      },
    );
  }

  Future<void> _lancerAnalyseAvecGestionErreur(BuildContext dialogContext, String symptomes) async {
    final pageContext = context;

    try {
      final specialitesRecommandees = _analyserSymptomes(symptomes);
      final medecinsCorrespondants = await _rechercherMedecinsParSpecialites(specialitesRecommandees);

      if (dialogContext.mounted) {
        Navigator.of(dialogContext).pop();
      }

      _afficherResultatsAnalyse(pageContext, symptomes, specialitesRecommandees, medecinsCorrespondants);

    } catch (e) {
      if (dialogContext.mounted) {
        Navigator.of(dialogContext).pop();
      }
      if (pageContext.mounted) {
        ScaffoldMessenger.of(pageContext).showSnackBar(
          SnackBar(content: Text("Erreur durant l'analyse: $e")),
        );
      }
    }
  }

  List<String> _analyserSymptomes(String symptomes) {
    final symptomesLower = symptomes.toLowerCase();
    final specialites = <String>[];

    final mappingSpecialites = {
      'cardiologue': ['cœur', 'cardiaque', 'pression', 'tension', 'thoracique', 'palpitation'],
      'dermatologue': ['peau', 'démangeaison', 'éruption', 'bouton', 'rougeur', 'eczéma'],
      'gastro-entérologue': ['ventre', 'digestif', 'estomac', 'nausée', 'vomissement', 'diarrhée', 'constipation'],
      'neurologue': ['tête', 'migraine', 'mémoire', 'neurologique', 'vertige', 'engourdissement'],
      'pneumologue': ['toux', 'respiratoire', 'essoufflement', 'poumon', 'asthme'],
      'rhumatologue': ['articulation', 'muscle', 'dos', 'rhumatisme', 'arthrose'],
      'gynécologue': ['menstruel', 'gynécologique', 'sein', 'utérus'],
      'urologue': ['urinaire', 'rein', 'vessie', 'prostate'],
      'psychiatre': ['dépression', 'anxiété', 'stress', 'sommeil', 'mental'],
    };

    mappingSpecialites.forEach((specialite, motsCles) {
      for (String motCle in motsCles) {
        if (symptomesLower.contains(motCle)) {
          if (!specialites.contains(specialite)) {
            specialites.add(specialite);
          }
          break;
        }
      }
    });

    if (specialites.isEmpty || symptomesLower.contains('fièvre') || symptomesLower.contains('grippe')) {
      specialites.add('Médecin généraliste');
    }

    return specialites;
  }

  Future<List<QueryDocumentSnapshot>> _rechercherMedecinsParSpecialites(List<String> specialites) async {
    if (specialites.isEmpty) return [];

    final allMedecins = <QueryDocumentSnapshot>[];

    for (String specialite in specialites) {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('medecins')
          .where('specialite', isEqualTo: specialite)
          .where('statut', isEqualTo: 'actif')
          .get();

      allMedecins.addAll(querySnapshot.docs);
    }

    final uniqueMedecins = <String, QueryDocumentSnapshot>{};
    for (var medecin in allMedecins) {
      uniqueMedecins[medecin.id] = medecin;
    }

    return uniqueMedecins.values.toList();
  }

  void _afficherResultatsAnalyse(BuildContext context, String symptomes, List<String> specialites, List<QueryDocumentSnapshot> medecins) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.medical_services, color: Colors.green),
            SizedBox(width: 8),
            Expanded(
              child: Text("Résultats de l'Analyse"),
            )
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: 200,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Basé sur vos symptômes:",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700]),
              ),
              Text(
                '"$symptomes"',
                style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12),
              ),
              const SizedBox(height: 16),

              const Text(
                "Spécialités recommandées:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Wrap(
                spacing: 8,
                children: specialites.map((specialite) => Chip(
                  label: Text(specialite),
                  backgroundColor: Colors.deepPurple[100],
                )).toList(),
              ),
              const SizedBox(height: 16),

              Text(
                "Médecins disponibles (${medecins.length}):",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              Expanded(
                child: medecins.isEmpty
                    ? const Center(
                  child: Text(
                    "Aucun médecin trouvé pour ces spécialités",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                )
                    : ListView.builder(
                  itemCount: medecins.length,
                  itemBuilder: (context, index) {
                    final medecin = medecins[index];
                    final data = medecin.data() as Map<String, dynamic>;
                    final nomComplet = '${data['prenom']} ${data['nom']}';
                    final specialite = data['specialite'] ?? 'Médecin';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.deepPurple[100],
                          child: Icon(Icons.medical_services, color: Colors.deepPurple),
                        ),
                        title: Text('Dr. $nomComplet'),
                        subtitle: Text(specialite),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.message, color: Colors.green, size: 20),
                              onPressed: () {
                                Navigator.pop(context);
                                _envoyerMessageMedecin(context, medecin.id, nomComplet);
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.person_add, color: Colors.blue, size: 20),
                              onPressed: () {
                                Navigator.pop(context);
                                _choisirMedecin(context, medecin.id, nomComplet);
                              },
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          _showMedecinDetails(context, data, nomComplet, medecin.id);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          ),
        ],
      ),
    );
  }

  void _ouvrirMessagerie(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MessageriePatientPage()),
    );
  }

  void _envoyerMessageMedecin(BuildContext context, String medecinId, String medecinNom) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );
      await Future.delayed(const Duration(milliseconds: 50));
      if (context.mounted) Navigator.of(context).pop();

      if (context.mounted) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => ConversationPage(
          expediteurId: userId,
          destinataireId: medecinId,
          destinataireNom: 'Dr. $medecinNom',
        )));
      }

    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors du démarrage de la conversation: $e")),
      );
    }
  }

  void _choisirMedecin(BuildContext context, String medecinId, String medecinNom) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vous devez être connecté pour choisir un médecin.")),
      );
      return;
    }

    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmation'),
        content: Text('Voulez-vous définir le Dr. $medecinNom comme votre médecin traitant ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirmation == true) {
      try {
        await FirebaseFirestore.instance.collection('patients').doc(userId).update({
          'medecinTraitantId': medecinId,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Dr. $medecinNom est maintenant votre médecin traitant.')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Une erreur est survenue: $e')),
        );
      }
    }
  }

  void _showMedecinDetails(BuildContext context, Map<String, dynamic> data, String nomComplet, String medecinId) {
    final specialite = data['specialite'] ?? 'Non spécifiée';
    final telephone = data['telephone'] ?? 'Non disponible';
    final adresse = data['adresse'] ?? 'Non disponible';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Dr. $nomComplet'),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              Text('Spécialité: $specialite'),
              const SizedBox(height: 8),
              Text('Téléphone: $telephone'),
              const SizedBox(height: 8),
              Text('Adresse: $adresse'),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Fermer'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  Widget buildCard(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: Colors.deepPurple),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: onTap,
      ),
    );


  }
}