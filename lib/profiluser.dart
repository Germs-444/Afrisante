//import 'dart:convert';
import 'dart:io'; // NOUVEAU: Pour File
//import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
//import 'package:firebase_storage/firebase_storage.dart'; // NOUVEAU: Pour FirebaseStorage
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // NOUVEAU: Pour ImagePicker et ImageSource
//import 'package:path/path.dart' as path; // NOUVEAU: Pour path.extension

// --- MOCKS/PLACEHOLDERS (Assurez-vous qu'ils sont corrects ou retirez-les si plus nécessaires) ---
// 1. AppLocalizations (Mock)
class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  // Exemple de traductions (adaptez selon vos besoins réels)
  String get profilTitle => locale.languageCode == 'fr' ? "Mon Profil" : "My Profile";
  String get editButtonTooltip => locale.languageCode == 'fr' ? "Modifier le profil" : "Edit Profile";
  String get loadingData => locale.languageCode == 'fr' ? "Chargement des données..." : "Loading data...";
  String get errorLoadingData => locale.languageCode == 'fr' ? "Erreur de chargement des données." : "Error loading data.";
  String get noDataAvailable => locale.languageCode == 'fr' ? "Aucune donnée disponible." : "No data available.";
  String get userNotConnected => locale.languageCode == 'fr' ? "Utilisateur non connecté." : "User not connected.";
  String get personalInfo => locale.languageCode == 'fr' ? "Informations Personnelles" : "Personal Information";
  String get healthInfo => locale.languageCode == 'fr' ? "Informations de Santé" : "Health Information";
  String get emailLabel => locale.languageCode == 'fr' ? "Email" : "Email";
  String get birthDateLabel => locale.languageCode == 'fr' ? "Date de naissance" : "Birth Date";
  String get genderLabel => locale.languageCode == 'fr' ? "Sexe" : "Gender";
  String get bloodGroupLabel => locale.languageCode == 'fr' ? "Groupe Sanguin" : "Blood Group";
  String get allergiesLabel => locale.languageCode == 'fr' ? "Allergies" : "Allergies";
  String get medicalHistoryLabel => locale.languageCode == 'fr' ? "Antécédents Médicaux" : "Medical History";
  String get documents => locale.languageCode == 'fr' ? "Documents" : "Documents";
  String get prescriptions => locale.languageCode == 'fr' ? "Ordonnances" : "Prescriptions";
  String get medicalResults => locale.languageCode == 'fr' ? "Résultats médicaux" : "Medical Results";
  String get notSpecified => locale.languageCode == 'fr' ? "Non spécifié" : "Not specified";
  String get noValue => locale.languageCode == 'fr' ? "N/A" : "N/A";

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  @override
  bool isSupported(Locale locale) => ['en', 'fr'].contains(locale.languageCode);
  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}



class ModifierProfilpage extends StatefulWidget {
  const ModifierProfilpage({super.key});

  @override
  State<ModifierProfilpage> createState() => _ModifierProfilpageState();
}

class _ModifierProfilpageState extends State<ModifierProfilpage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  final TextEditingController _dateNaissanceController = TextEditingController();
  final TextEditingController _allergiesController = TextEditingController();
  final TextEditingController _antecedentsController = TextEditingController();

  String? _sexe;
  String? _groupeSanguin;

  final List<String> _groupesSanguins = ['A+', 'A−', 'B+', 'B−', 'AB+', 'AB−', 'O+', 'O−'];
  final List<String> _sexes = ['Homme', 'Femme', 'Autre'];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _chargerDonneesUtilisateur();
  }

  Future<void> _chargerDonneesUtilisateur() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('patients')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          // CORRECTION: Noms de champs compatibles avec votre inscription
          _nomController.text = data['nom'] ?? '';
          _prenomController.text = data['prenom'] ?? '';
          _emailController.text = data['email'] ?? '';
          _telephoneController.text = data['telephone'] ?? '';
          _dateNaissanceController.text = data['dateNaissance'] ?? '';
          _allergiesController.text = data['allergies'] ?? '';
          _antecedentsController.text = data['antecedentsMedicaux'] ?? '';
          _sexe = data['sexe'];
          _groupeSanguin = data['groupeSanguin'];
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _enregistrerModifications() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        // CORRECTION: Noms de champs compatibles avec votre inscription
        await FirebaseFirestore.instance
            .collection('patients')
            .doc(user.uid)
            .update({
          'nom': _nomController.text.trim(),
          'prenom': _prenomController.text.trim(),
          'email': _emailController.text.trim(),
          'telephone': _telephoneController.text.trim(),
          'dateNaissance': _dateNaissanceController.text.trim(),
          'sexe': _sexe,
          'groupeSanguin': _groupeSanguin,
          'allergies': _allergiesController.text.trim(),
          'antecedentsMedicaux': _antecedentsController.text.trim(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profil mis à jour avec succès!")),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Modifier le profil"),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _enregistrerModifications,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text(
                "Informations Personnelles",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _prenomController,
                decoration: const InputDecoration(
                  labelText: "Prénom",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(
                  labelText: "Nom",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _telephoneController,
                decoration: const InputDecoration(
                  labelText: "Téléphone",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _dateNaissanceController,
                decoration: const InputDecoration(
                  labelText: "Date de naissance",
                  border: OutlineInputBorder(),
                  hintText: "JJ/MM/AAAA",
                ),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _sexe,
                decoration: const InputDecoration(
                  labelText: "Sexe",
                  border: OutlineInputBorder(),
                ),
                items: _sexes.map((sexe) {
                  return DropdownMenuItem(
                    value: sexe,
                    child: Text(sexe),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _sexe = value),
              ),
              const SizedBox(height: 30),

              const Text(
                "Informations Médicales",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple),
              ),
              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                initialValue: _groupeSanguin,
                decoration: const InputDecoration(
                  labelText: "Groupe sanguin",
                  border: OutlineInputBorder(),
                ),
                items: _groupesSanguins.map((groupe) {
                  return DropdownMenuItem(
                    value: groupe,
                    child: Text(groupe),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _groupeSanguin = value),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _allergiesController,
                decoration: const InputDecoration(
                  labelText: "Allergies",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _antecedentsController,
                decoration: const InputDecoration(
                  labelText: "Antécédents médicaux",
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 40),

              ElevatedButton(
                onPressed: _enregistrerModifications,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Enregistrer les modifications",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    _dateNaissanceController.dispose();
    _allergiesController.dispose();
    _antecedentsController.dispose();
    super.dispose();
  }
}

class DocumentsPage extends StatelessWidget {
  final String documentType;
  const DocumentsPage({super.key, required this.documentType});



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ordonnance")),
      body: Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Padding(
                  padding: const EdgeInsets.all(20), //
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                    Text("🧑‍ Ordonnance Sécurisée", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Divider(),
                    SizedBox(height: 30),
                    Text(" Patient : ", style: TextStyle(fontWeight: FontWeight.w500)),
                    SizedBox(height: 30),

                    Text("Date : ", style: TextStyle(fontWeight: FontWeight.w500)),
                    SizedBox(height: 30),
                    Text("Médicaments :", style: TextStyle(fontWeight: FontWeight.w500)),
                    Text("*"),
                    Text("*"),
                    Text("*"),
                    SizedBox(height: 60),
                    Text("Examens :", style: TextStyle(fontWeight: FontWeight.w500)),
                    Text("*"),
                    Text("*"),
                      Text("*"),
                    SizedBox(height: 50),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text("Nom du soignant ", textAlign: TextAlign.right,style: TextStyle(fontWeight: FontWeight.w800,
                      decoration: TextDecoration.underline,
                      )),
                    ),



                  ])))));
  }
}
// --- Fin des MOCKS/PLACEHOLDERS ---




class ProfilUserPage extends StatefulWidget {
  const ProfilUserPage({super.key});

  @override
  State<ProfilUserPage> createState() => _ProfilUserPageState();
}

class _ProfilUserPageState extends State<ProfilUserPage> {
  User? _currentUser;
  Stream<DocumentSnapshot<Map<String, dynamic>>>? _userDocumentStream;
  final ImagePicker _picker = ImagePicker();
  File? _localImage;

  @override
  void initState() {
    super.initState();
    _currentUser = FirebaseAuth.instance.currentUser;
    if (_currentUser != null) {
      _userDocumentStream = FirebaseFirestore.instance
          .collection('patients')
          .doc(_currentUser!.uid)
          .snapshots()
          .cast<DocumentSnapshot<Map<String, dynamic>>>();

      _loadLocalImage();
    }

    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (mounted) {
        setState(() {
          _currentUser = user;
          if (_currentUser != null) {
            _userDocumentStream = FirebaseFirestore.instance
                .collection('patients')
                .doc(_currentUser!.uid)
                .snapshots()
                .cast<DocumentSnapshot<Map<String, dynamic>>>();
            _loadLocalImage();
          } else {
            _userDocumentStream = null;
          }
        });
      }
    });
  }

  // Charger l'image locale
  Future<void> _loadLocalImage() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final imagePath = '${directory.path}/profile_${_currentUser!.uid}.jpg';
      final file = File(imagePath);

      if (await file.exists()) {
        setState(() {
          _localImage = file;
        });
      }
    } catch (e) {
      print("Erreur chargement image locale: $e");
    }
  }

  // Sauvegarder l'image localement
  Future<void> _saveImageLocally(File imageFile) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final imagePath = '${directory.path}/profile_${_currentUser!.uid}.jpg';
      await imageFile.copy(imagePath);

      setState(() {
        _localImage = File(imagePath);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Photo sauvegardée localement")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur sauvegarde: $e")),
      );
    }
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 800,
      );

      if (pickedFile != null) {
        await _saveImageLocally(File(pickedFile.path));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e")),
      );
    }
  }

  Future<void> seDeconnecter(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, '/Connexion');
  }

  // CORRECTION: Fonction compatible avec votre inscription
  String _getStringValue(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Mon Profil")),
        body: const Center(child: Text("Utilisateur non connecté")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mon Profil"),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ModifierProfilpage()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _userDocumentStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Erreur: ${snapshot.error}"));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Aucune donnée trouvée"));
          }

          final userData = snapshot.data!.data()!;

          // CORRECTION: Noms de champs compatibles avec votre inscription
          String prenom = _getStringValue(userData, 'prenom'); // ← 'prenom' en minuscule
          String nom = _getStringValue(userData, 'nom');       // ← 'nom' en minuscule
          String email = _getStringValue(userData, 'email');
          String telephone = _getStringValue(userData, 'telephone');
          String dateNaissance = _getStringValue(userData, 'dateNaissance');
          String sexe = _getStringValue(userData, 'sexe');
          String groupeSanguin = _getStringValue(userData, 'groupeSanguin');
          String allergies = _getStringValue(userData, 'allergies');
          String antecedents = _getStringValue(userData, 'antecedentsMedicaux');

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // Photo de profil LOCALE
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey.shade300,
                      backgroundImage: _localImage != null
                          ? FileImage(_localImage!)
                          : null,
                      child: _localImage == null
                          ? const Icon(Icons.person, size: 60, color: Colors.deepPurple)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              builder: (context) => Container(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ListTile(
                                      leading: const Icon(Icons.photo_library),
                                      title: const Text('Galerie'),
                                      onTap: () {
                                        Navigator.pop(context);
                                        pickImage(ImageSource.gallery);
                                      },
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.camera_alt),
                                      title: const Text('Caméra'),
                                      onTap: () {
                                        Navigator.pop(context);
                                        pickImage(ImageSource.camera);
                                      },
                                    ),
                                    if (_localImage != null)
                                      ListTile(
                                        leading: const Icon(Icons.delete, color: Colors.red),
                                        title: const Text('Supprimer la photo', style: TextStyle(color: Colors.red)),
                                        onTap: () {
                                          setState(() {
                                            _localImage = null;
                                          });
                                          // Supprimer le fichier local
                                          final file = _localImage;
                                          if (file != null) {
                                            file.delete();
                                          }
                                          Navigator.pop(context);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text("Photo supprimée")),
                                          );
                                        },
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: Text(
                  "$prenom $nom".trim(),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 8),

              Center(
                child: Text(
                  email,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),

              const SizedBox(height: 30),

              // Informations personnelles
              _buildSection(
                "Informations Personnelles",
                [
                  _buildInfoTile(Icons.phone, "Téléphone", telephone),
                  _buildInfoTile(Icons.cake, "Date de naissance", dateNaissance),
                  _buildInfoTile(Icons.wc, "Sexe", sexe),
                ],
              ),

              // Informations médicales
              _buildSection(
                "Informations Médicales",
                [
                  _buildInfoTile(Icons.bloodtype, "Groupe sanguin", groupeSanguin),
                  _buildInfoTile(Icons.warning, "Allergies", allergies),
                  _buildInfoTile(Icons.medical_services, "Antécédents médicaux", antecedents),
                ],
              ),

              // Bouton déconnexion
              const SizedBox(height: 40),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 50),
                child: ElevatedButton.icon(
                  onPressed: () => seDeconnecter(context),
                  icon: const Icon(Icons.logout),
                  label: const Text("Se déconnecter", style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
        ),
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Column(children: children),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.deepPurple, size: 28),
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
      subtitle: Text(
        value.isEmpty ? "Non renseigné" : value, // Affiche "Non renseigné" si vide
        style: const TextStyle(fontSize: 15, height: 1.4),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}