import 'package:afrisante/userpage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignUP extends StatefulWidget {
  const SignUP({super.key});

  @override
  State<SignUP> createState() => _SignUpState();
}

class _SignUpState extends State<SignUP> {
  final formKey = GlobalKey<FormState>();
  final confNameController = TextEditingController();
  final EmailController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final dateNaissanceController = TextEditingController();
  final TextEditingController nomController = TextEditingController();
  String? selectedSexe;
  String? groupeSanguin;
  final TextEditingController allergiesController = TextEditingController();
  final TextEditingController antecedentsController = TextEditingController();
  final List<String> groupesDisponibles = ['A+', 'A−', 'B+', 'B−', 'AB+', 'AB−', 'O+', 'O−'];

  @override
  void dispose() {
    confNameController.dispose();
    EmailController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    dateNaissanceController.dispose();
    allergiesController.dispose();
    antecedentsController.dispose();
    super.dispose();
  }

  void register() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Inscription en cours...")),
    );
    FocusScope.of(context).requestFocus(FocusNode());

    try {
      // 1. Créer le compte patient dans Firebase Auth
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: EmailController.text,
        password: passwordController.text,
      );

      final patientUid = userCredential.user?.uid;

      if (patientUid != null) {
        // 2. Enregistrer dans la collection 'patients' SANS médecinId
        await FirebaseFirestore.instance.collection('patients').doc(patientUid).set({
          'nom': nomController.text,
          'prenom': usernameController.text,
          'email': EmailController.text,
          'dateNaissance': dateNaissanceController.text,
          'sexe': selectedSexe,
          'groupeSanguin': groupeSanguin,
          'allergies': allergiesController.text,
          'antecedentsMedicaux': antecedentsController.text,
          'dateCreation': FieldValue.serverTimestamp(),
          'role': 'patient',
          'statut': 'sans_medecin', // Statut initial sans médecin
          'medecinId': null, // Aucun médecin assigné au départ
        });

        // 3. Optionnel: Enregistrer dans 'Inscription'
        CollectionReference InscriptionRef = FirebaseFirestore.instance.collection('Inscription');
        await InscriptionRef.add({
          'Name': confNameController.text,
          'prenom': usernameController.text,
          'email': EmailController.text,
          'DateNaissance': dateNaissanceController.text,
          'Nom': nomController.text,
          'Sexe': selectedSexe,
          'groupeSanguin': groupeSanguin,
          'allergies': allergiesController.text,
          'antecedentsMedicaux': antecedentsController.text,
          'patientId': patientUid,
        });

        await Future.delayed(const Duration(milliseconds: 400));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Inscription réussie! Vous pourrez choisir votre médecin dans votre espace.")),
          );

          // Redirection vers PageUser
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => PageUser()),
          );
        }
      }

    } on FirebaseAuthException catch (e) {
      final msg = switch (e.code) {
        'email-already-in-use' => 'Cet e-mail est déjà utilisé.',
        'weak-password' => 'Le mot de passe est trop faible.',
        'invalid-email' => 'L\'adresse e-mail n\'est pas valide.',
        _ => 'Erreur d\'inscription inconnue.'
      };

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAA4F4),
      appBar: AppBar(
        title: const Text("Inscription Patient"),
        backgroundColor: Colors.blue,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                // Information
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Inscrivez-vous maintenant. Vous pourrez choisir votre médecin traitant après l\'inscription.',
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Champ Nom
                Container(
                  margin: const EdgeInsets.only(bottom: 25),
                  child: TextFormField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person),
                      labelText: "Nom",
                      hintText: 'Entrer votre nom',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Tu dois completer ce Champs";
                      }
                      return null;
                    },
                    controller: nomController,
                  ),
                ),

                // Champ Prénom
                Container(
                  margin: const EdgeInsets.only(bottom: 25),
                  child: TextFormField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person),
                      labelText: "Prenom",
                      hintText: 'Entrer votre prenom',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Tu dois completer ce Champs";
                      }
                      return null;
                    },
                    controller: usernameController,
                  ),
                ),

                // Champ Email
                Container(
                  margin: const EdgeInsets.only(bottom: 25),
                  child: TextFormField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.email),
                      labelText: "Boite mail",
                      hintText: 'Entrer votre boite email',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null ||
                          value.isEmpty ||
                          !value.contains('@') ||
                          !value.contains('.')) {
                        return "Veuillez entrer une adresse e-mail valide";
                      }
                      return null;
                    },
                    controller: EmailController,
                  ),
                ),

                // Date de naissance
                Container(
                  margin: const EdgeInsets.only(bottom: 25),
                  child: TextFormField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.date_range),
                      labelText: "Date de naissance (JJ/MM/AAAA)",
                      hintText: 'Sélectionner votre date de naissance',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                    controller: dateNaissanceController,
                    keyboardType: TextInputType.datetime,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Tu dois completer ce Champs";
                      }
                      return null;
                    },
                    onTap: () async {
                      FocusScope.of(context).requestFocus(FocusNode());
                      DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now());
                      if (pickedDate != null) {
                        String formattedDate = "${pickedDate.day.toString().padLeft(2, '0')}/${pickedDate.month.toString().padLeft(2, '0')}/${pickedDate.year}";
                        dateNaissanceController.text = formattedDate;
                      }
                    },
                  ),
                ),

                // Groupe sanguin
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.bloodtype, color: Colors.red),
                      labelText: "Groupe sanguin",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    initialValue: groupeSanguin,
                    items: groupesDisponibles.map((groupe) {
                      return DropdownMenuItem<String>(
                        value: groupe,
                        child: Text(groupe),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => groupeSanguin = value),
                    validator: (value) => value == null ? "Veuillez choisir un groupe sanguin" : null,
                  ),
                ),

                const SizedBox(height: 16),

                // Allergies
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: TextFormField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.add_box_sharp, color: Colors.orange),
                      labelText: "Allergies",
                      hintText: 'Ex: Intolérance aux fruits',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    maxLines: 2,
                    controller: allergiesController,
                  ),
                ),

                const SizedBox(height: 16),

                // Antécédents médicaux
                Container(
                  child: TextFormField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.medical_information),
                      labelText: "Antécédents médicaux",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    maxLines: 3,
                    controller: antecedentsController,
                  ),
                ),

                const SizedBox(height: 16),

                // Mot de passe
                Container(
                  margin: const EdgeInsets.only(bottom: 25),
                  child: TextFormField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock),
                      labelText: "Créer un mot de passe",
                      hintText: 'Entrer votre mot de passe',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Tu dois completer ce Champs";
                      }
                      if (value.length < 6) {
                        return "Le mot de passe doit contenir au moins 6 caractères";
                      }
                      return null;
                    },
                    controller: passwordController,
                  ),
                ),

                // Confirmation mot de passe
                Container(
                  margin: const EdgeInsets.only(bottom: 25),
                  child: TextFormField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline),
                      labelText: "Confirmer votre mot de passe",
                      hintText: 'Retapez votre mot de passe',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                    obscureText: true,
                    controller: confirmPasswordController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Tu dois completer ce Champs";
                      }
                      if (value != passwordController.text) {
                        return "Les mots de passe ne correspondent pas";
                      }
                      return null;
                    },
                  ),
                ),

                // Sexe
                Container(
                  margin: const EdgeInsets.only(bottom: 25),
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.wc),
                      labelText: "Sexe",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    initialValue: selectedSexe,
                    items: ["Homme", "Femme", "Autre"].map((sexe) {
                      return DropdownMenuItem<String>(
                        value: sexe,
                        child: Text(sexe),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedSexe = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Tu dois choisir ton sexe";
                      }
                      return null;
                    },
                  ),
                ),

                // Bouton d'inscription
                ElevatedButton(
                  onPressed: register,
                  child: const Text("S'inscrire"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}