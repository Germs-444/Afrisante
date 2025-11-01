//import 'package:afrisante/MainPage.dart';
import 'package:afrisante/profiluser.dart';
import 'package:afrisante/userpage.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
//import 'package:intl/intl.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'Connexion.dart';
import 'DocSidebar.dart';
import 'MedecinInscription.dart';
import 'MessagerieDediee.dart';
import 'PublicationPage.dart';
import 'Sign in med.dart';
import 'SignUp.dart'; // Assurez-vous que ce fichier existe et est correctement nommé
import 'UserMedecin.dart' hide MessagerieMedecin;
import 'firebase_options.dart';
// import 'package:water_drop_nav_bar/water_drop_nav_bar.dart'; // Commenté car remplacé
import 'homepage.dart'; // Assurez-vous que ce fichier existe et est correctement nommé



void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); //pour determiner sur quel apk nous somme
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

    setCurrentIndex(int index) {
    setState(() {

    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(

      home: const Home_page(),
     // initialRoute: '/homepage',
      routes: {
        '/Home': (context) => const Home_page(),
        '/SignUp': (context) => const SignUP(),
        '/PageUser': (context) => const PageUser(),
        '/Connexion': (context) => const Connexion(),
        '/Profil': (context) => const ProfilUserPage(),

        '/PublicationPage': (context) => const PublicationPage(),
        '/MedecinInscription': (context) => const MedecinInscription(),
        '/UserMedecin': (context) => const UserMedecin(),
        '/MessagerieMedecin': (context) =>  MessagerieMedecin(),
        '/Docsidebar': (context) => Docsidebar(onNavigate: (String route) {  }, Name: '', specialite: '',),
        '/ConnexionMedecin': (context) => const ConnexionMedecin(),
      },
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr'),
        Locale('en'),
      ],


      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),


    );
        }

}
