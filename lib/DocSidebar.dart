import 'package:flutter/material.dart';



class Docsidebar extends StatelessWidget {


  final Function(String route) onNavigate;
  final String Name;
  final String specialite;

  const Docsidebar({
    super.key,
    required this.onNavigate,
    required this.Name,
    required this.specialite,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: <Widget>[
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            accountName: Text('Dr. $Name'),
            accountEmail: Text(specialite),
            currentAccountPicture: CircleAvatar(
              backgroundImage: AssetImage('assets/images/doc.jpg'),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                _buildDrawerItem(Icons.dashboard, 'Tableau de bord', '/Dashboard'),
                _buildDrawerItem(Icons.people, 'Mes patients', '/Patients'),
                _buildDrawerItem(Icons.calendar_today, 'Rendez-vous', '/Appointments'),
                _buildDrawerItem(Icons.medical_services, 'Dossiers médicaux', '/MedicalRecords'),
                _buildDrawerItem(Icons.description, 'Ordonnances', '/Prescriptions'),
                _buildDrawerItem(Icons.bar_chart, 'Statistiques', '/Statistics'),
                _buildDrawerItem(Icons.settings, 'Paramètres', '/Settings'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, String route) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title),
      onTap: () => onNavigate(route),
    );
  }
}