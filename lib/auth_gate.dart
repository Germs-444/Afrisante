import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'homepage.dart';
import 'Connexion.dart';

class auth_gate extends StatelessWidget {
  const auth_gate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?> (
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              body: Center(
                child: CircularProgressIndicator(),  // indicateur de chargement

              ),
            );
          }
          // utilisateur cnnte
          if (snapshot.hasData) {
            return const Home_page(); // page d'accueil
          }
          //non connecte
          return const Connexion();
        }
          );
  }
}
