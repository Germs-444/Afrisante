import 'package:flutter/material.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});
//FONCTion pr construire les cartes sur le tableau de bord.
  Widget buildDashboardCard(IconData icon, Color iconColor, String title, String value) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      clipBehavior: Clip.antiAlias, // pr un meilleur clipping aux bords arrondis
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 40, color: iconColor),
            SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87, // Couleur ajoutée pour la cohérence
              ),
              overflow: TextOverflow.ellipsis, // Gestion du débordement
              maxLines: 2, // Permettre jusqu'à 2 lignes pour le titre
            ),
            SizedBox(height: 5),
            Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              overflow: TextOverflow.ellipsis, // Gestion du débordement
              maxLines: 1, // Une seule ligne pour la valeur
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text('Admin Page',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.lightGreen)),
      centerTitle: true,
      ),
      body: GridView.count(
        crossAxisCount: 2, // Nombre de colonnes
        crossAxisSpacing: 10,// Espacement entre les colonnes
        mainAxisSpacing: 10,// Espacement entre les lignes
        padding: EdgeInsets.all(10), // Marge autour de la grille
        children: [
          buildDashboardCard(Icons.group,Colors.blue, "Total Patients", "0"),
          buildDashboardCard(Icons.medical_services,Colors.purple, "Total Doctor", "0"),
          buildDashboardCard(Icons.event_note,Colors.blue, "Appointments", "0"),
      ]),
      drawer: Drawer(
        backgroundColor: Colors.indigo[900],
        child: ListView(
            padding: EdgeInsets.zero,
            children: [
            DrawerHeader(
              decoration: BoxDecoration( color: Colors.indigo[700]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.local_hospital, color: Colors.white,size: 30),
                  SizedBox(height: 10), // Corrected: height instead of width
                  Text("Afrisante", style: TextStyle(color: Colors.white, fontSize: 20),)
                ],),),


            ListTile(title: Text("Dashboard", style: TextStyle(color: Colors.white),),leading: Icon(Icons.dashboard, color: Colors.white),
          onTap: () {
            Navigator.pushNamed(context, '/dashboard');},),

            ListTile(title: Text("Liste Patients", style: TextStyle(color: Colors.white)),leading: Icon(Icons.group, color: Colors.white ),onTap: () { // Added style and icon color
              Navigator.pushNamed(context, '/dashboard');
            },),
            ListTile(title: Text("Liste Medecin soignant", style: TextStyle(color: Colors.white)),leading: Icon(Icons.medical_information, color: Colors.white), // Added style and icon color
                onTap: () {
                  Navigator.pushNamed(context, '/dashboard');
                },),
            ListTile(title: Text("Rendez-vous", style: TextStyle(color: Colors.white)),leading: Icon(Icons.phone_in_talk, color: Colors.white),onTap: () { // Added style and icon color
              Navigator.pushNamed(context, '/dashboard');
            },),
            ListTile(title: Text("Liste Ordonnances", style: TextStyle(color: Colors.white)),leading: Icon(Icons.description, color: Colors.white),onTap: () { // Added style and icon color
              Navigator.pushNamed(context, '/dashboard');
            },),
            ListTile(title: Text("Rapport", style: TextStyle(color: Colors.white)),leading: Icon(Icons.report, color: Colors.white),onTap: () { // Added style and icon color
              Navigator.pushNamed(context, '/dashboard');
            },),
            ListTile(title: Text("Paramètres", style: TextStyle(color: Colors.white)),leading: Icon(Icons.settings, color: Colors.white),onTap: () { // Added style and icon color
              Navigator.pushNamed(context, '/dashboard');
            },),
            Divider(color: Colors.white24,), // Corrected color for better visibility
            ListTile(title: Text("F.A.Q", style: TextStyle(color: Colors.white)),leading: Icon(Icons.question_answer, color: Colors.white),onTap: () { // Added style and icon color
              Navigator.pushNamed(context, '/dashboard');
            },),
            ListTile(title: Text("Aide", style: TextStyle(color: Colors.white)),leading: Icon(Icons.help, color: Colors.white),onTap: () { // Added style and icon color
              Navigator.pushNamed(context, '/dashboard');
            },),
            ])




      )



    );



  }



}
