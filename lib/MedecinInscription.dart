import 'package:afrisante/Sign%20in%20med.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

class MedecinInscription extends StatefulWidget {
  const MedecinInscription({super.key});

  @override
  State<MedecinInscription> createState() => _MedecinInscriptionState();
}

class _MedecinInscriptionState extends State<MedecinInscription> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _motDePasseController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  final TextEditingController _onmcController = TextEditingController(text: "ONMC/");
  String? specialite = '';
  String _completePhoneNumber = '';

  final List<String> specialites = [
    "Médecin généraliste",
    "Cardiologue",
    "Pédiatre",
    "Gynécologue",
    "Dermatologue",
    "Neurologue",
    "Psychiatre",
    "Radiologue",
    "Anesthésiste",
    "Chirurgien",
    "Chirurgien orthopédiste",
    "Chirurgien plasticien",
    "Ophtalmologue",
    "ORL",
    "Urologue",
    "Endocrinologue",
    "Hématologue",
    "Oncologue",
    "Interniste",
    "Urgentiste",
    "Médecin du travail",
    "Médecin nucléaire",
    "Médecin rééducateur",
    "Médecin de santé publique",
    "Médecin légiste",
    "Pharmacologue",
    "Néphrologue",
    "Pneumologue",
    "Rhumatologue",
    "Gériatre",
    "Allergologue",
    "Gastro-entérologue",
    "Infirmier",
    "Infirmier anesthésiste",
    "Infirmier bloc opératoire",
    "Aide-soignant",
    "Auxiliaire de puériculture",
    "Ambulancier",
    "Kinésithérapeute",
    "Orthophoniste",
    "Orthoptiste",
    "Pédicure-podologue",
    "Ergothérapeute",
    "Psychomotricien",
    "Diététicien",
    "Sage-femme",
   ];

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    _motDePasseController.dispose();
    _onmcController.dispose();
    super.dispose();
  }

  Future<void> _registerUser() async {
    if (_formKey.currentState!.validate()) {
      try {
        // Afficher un indicateur de chargement
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );

        // 1. Créer l'utilisateur dans Firebase Auth
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _motDePasseController.text.trim(),
        );

        final User user = userCredential.user!;
        final String uid = user.uid;

        // 2. Enregistrer les informations dans Firestore
        await FirebaseFirestore.instance.collection('medecins').doc(uid).set({
          'nom': _nomController.text.trim(),
          'telephone': _completePhoneNumber.isNotEmpty ? _completePhoneNumber : _telephoneController.text.trim(),
          'email': _emailController.text.trim(),
          'specialite': specialite ?? '',
          'numeroONMC': _onmcController.text.trim(),
          'dateInscription': FieldValue.serverTimestamp(),
          'uid': uid, // Stocker l'UID pour référence
        });

        // Fermer le dialog de chargement
        Navigator.pop(context);

        // Afficher un message de succès
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Compte créé avec succès !'),
            backgroundColor: Colors.green,
          ),
        );

        // Naviguer vers la page UserMedecin
        Navigator.pushNamedAndRemoveUntil(
            context,
            '/UserMedecin',
                (route) => false
        );

        print('Médecin enregistré avec succès avec l\'UID: $uid');

      } on FirebaseAuthException catch (e) {
        // Fermer le dialog de chargement en cas d'erreur
        Navigator.pop(context);

        String errorMessage = "Une erreur est survenue";

        if (e.code == 'weak-password') {
          errorMessage = 'Le mot de passe est trop faible';
        } else if (e.code == 'email-already-in-use') {
          errorMessage = 'Un compte avec cet email existe déjà';
        } else if (e.code == 'invalid-email') {
          errorMessage = 'Adresse email invalide';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
          ),
        );
      } catch (e) {
        // Fermer le dialog de chargement en cas d'erreur
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur : ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Inscription Médecin"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/femmedoc.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Container(
            color: const Color.fromRGBO(255, 255, 255, 0.85),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const Text(
                        "Créez votre compte médecin",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextFormField(
                        controller: _nomController,
                        decoration: InputDecoration(
                          labelText: "Nom complet",
                          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          hintText: "Entrez votre nom",
                          hintStyle: const TextStyle(color: Colors.grey),
                          filled: true,
                          fillColor: Colors.blue.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: const Icon(Icons.person),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return "Veuillez entrer votre nom";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: "Email",
                          labelStyle: const TextStyle(fontWeight: FontWeight.w500),
                          hintText: "exemple@domaine.com",
                          filled: true,
                          fillColor: Colors.blue.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: const Icon(Icons.email),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return "Veuillez entrer une adresse e-mail";
                          } else if (!val.contains('@')) {
                            return "Adresse e-mail invalide";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: "Spécialité",
                          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                          filled: true,
                          fillColor: Colors.blue.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: const Icon(Icons.medical_services),
                        ),
                        initialValue: specialite!.isEmpty ? null : specialite,
                        hint: const Text("Sélectionnez une spécialité"),
                        items: [
                          ...specialites.map((spec) {
                            return DropdownMenuItem(
                              value: spec,
                              child: Text(spec),
                            );
                          }).toList(),
                        ],
                        onChanged: (val) => setState(() => specialite = val ?? ""),
                        validator: (val) => val == null || val.isEmpty ? "Veuillez choisir une spécialité" : null,
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _motDePasseController,
                        decoration: InputDecoration(
                          labelText: "Mot de passe",
                          labelStyle: const TextStyle(fontWeight: FontWeight.w500),
                          hintText: "Minimum 8 caractères",
                          filled: true,
                          fillColor: Colors.blue.shade50,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)
                          ),
                          prefixIcon: const Icon(Icons.lock),
                        ),
                        obscureText: true,
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return "Veuillez entrer un mot de passe";
                          } else if (val.length < 8) {
                            return "Le mot de passe doit contenir au moins 8 caractères";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      IntlPhoneField(
                        controller: _telephoneController,
                        decoration: InputDecoration(
                          labelText: 'Numéro de téléphone',
                          filled: true,
                          fillColor: Colors.blue.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(),
                          ),
                        ),
                        initialCountryCode: 'CM',
                        onChanged: (phone) {
                          setState(() {
                            _completePhoneNumber = phone.completeNumber;
                          });
                        },
                        validator: (phone) {
                          if (phone == null || phone.number.isEmpty) {
                            return 'Veuillez entrer un numéro de téléphone';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _onmcController,
                        decoration: InputDecoration(
                          labelText: "Numéro ONMC",
                          labelStyle: const TextStyle(fontWeight: FontWeight.w500),
                          filled: true,
                          fillColor: Colors.blue.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: const Icon(Icons.badge),
                        ),
                        validator: (val) {
                          final regex = RegExp(r'^ONMC/\d{4,5}/\d{4}$');
                          if (val == null || val.isEmpty) {
                            return 'Ce champ est requis';
                          } else if (!regex.hasMatch(val)) {
                            return 'Format ONMC invalide (ex: ONMC/12345/2023)';
                          }
                          return null;
                        },
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9/]')),
                        ],
                      ),

                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _registerUser, // ✅ CORRIGÉ ICI - Appel direct de la fonction
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Créer votre compte",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

    //                   TextButton(
    //                     onPressed: () {  if (FirebaseAuth.instance.currentUser == null) {
    // // Si la connexion est réussie :
    // Navigator.pushReplacement(
    // context,
    // MaterialPageRoute(builder: (_) => const ConnexionMedecin()),
    // );
    // }}, // Retour à la page précédente
    //
    //                     child: const Text(
    //                       "Déjà un compte ? Se connecter",

    // DANS VOTRE PAGE D'INSCRIPTION (MedecinInscription.dart)



    Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
    const Text("Déjà un compte ? "),
    GestureDetector(
    onTap: () {

    Navigator.pushNamed(context, '/ConnexionMedecin');
    },
    child: const Text(
    "Se connecter",
    style: TextStyle(
    color: Colors.blue,
    fontWeight: FontWeight.bold,
    ),
    ),
    ),
    ],
    )


                  ]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}