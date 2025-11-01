import 'package:afrisante/userpage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Publication {
  final String id;
  final String patientId;
  final String description;
  final List<String> symptomes;
  final String localisation;
  final int intensite;
  final String duree;
  final DateTime dateCreation;
  final bool estAnonyme;
  final String statut; // 'brouillon', 'publié', 'archivé'
  final List<String>? photosUrls;
  final List<String>? documentsUrls;
  final String? contexteMedical;
  final String? modeVie;
  final String? typeConsultation;
  final String? budget;
  final List<String>? specialitesCibles;
  final int? vuesCount;
  final int? reponsesCount;

  Publication({
    required this.id,
    required this.patientId,
    required this.description,
    required this.symptomes,
    required this.localisation,
    required this.intensite,
    required this.duree,
    required this.dateCreation,
    this.estAnonyme = true,
    this.statut = 'brouillon',
    this.photosUrls,
    this.documentsUrls,
    this.contexteMedical,
    this.modeVie,
    this.typeConsultation,
    this.budget,
    this.specialitesCibles,
    this.vuesCount = 0,
    this.reponsesCount = 0,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'patientId': patientId,
      'description': description,
      'symptomes': symptomes,
      'localisation': localisation,
      'intensite': intensite,
      'duree': duree,
      'dateCreation': Timestamp.fromDate(dateCreation),
      'estAnonyme': estAnonyme,
      'statut': statut,
      'photosUrls': photosUrls ?? [],
      'documentsUrls': documentsUrls ?? [],
      'contexteMedical': contexteMedical,
      'modeVie': modeVie,
      'typeConsultation': typeConsultation,
      'budget': budget,
      'specialitesCibles': specialitesCibles ?? [],
      'vuesCount': vuesCount,
      'reponsesCount': reponsesCount,
    };
  }
}

class PublicationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> creerPublication(Publication publication) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Non connecté');

    await _firestore
        .collection('publications')
        .doc(publication.id)
        .set(publication.toFirestore());
  }

  Stream<List<Publication>> getPublicationsPatient(String patientId) {
    return _firestore
        .collection('publications') // Correction: 'publications' au lieu de 'publication'
        .where('patientId', isEqualTo: patientId)
        .orderBy('dateCreation', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => _publicationFromFirestore(doc.data(), doc.id))
        .toList());
  }

  Publication _publicationFromFirestore(Map<String, dynamic> data, String id) {
    return Publication(
      id: id,
      patientId: data['patientId'] ?? '',
      description: data['description'] ?? '',
      symptomes: List<String>.from(data['symptomes'] ?? []),
      localisation: data['localisation'] ?? '',
      intensite: data['intensite'] ?? 5,
      duree: data['duree'] ?? '',
      dateCreation: (data['dateCreation'] as Timestamp).toDate(),
      estAnonyme: data['estAnonyme'] ?? true,
      statut: data['statut'] ?? 'brouillon',
      photosUrls: List<String>.from(data['photosUrls'] ?? []),
      documentsUrls: List<String>.from(data['documentsUrls'] ?? []),
      contexteMedical: data['contexteMedical'],
      modeVie: data['modeVie'],
      typeConsultation: data['typeConsultation'],
      budget: data['budget'],
      specialitesCibles: List<String>.from(data['specialitesCibles'] ?? []),
      vuesCount: data['vuesCount'] ?? 0,
      reponsesCount: data['reponsesCount'] ?? 0,
    );
  }
}

class PublicationPage extends StatefulWidget {
  const PublicationPage({Key? key}) : super(key: key);

  @override
  State<PublicationPage> createState() => _PublicationPageState();
}

class _PublicationPageState extends State<PublicationPage> {
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _contexteController = TextEditingController();
  final TextEditingController _modeVieController = TextEditingController();
  final List<String> _symptomesSelectionnes = [];
  String _localisation = '';
  int _intensite = 5;
  String _duree = '';
  bool _estAnonyme = true;
  bool _isLoading = false;

  // NOUVEAUX CHAMPS PHASE 2
  String _typeConsultation = 'présentiel';
  String _budget = 'standard';
  final List<String> _specialitesSelectionnees = [];
  final List<String> _photosUrls = [];
  final List<String> _documentsUrls = [];
  int _currentStep = 0;

  // Listes étendues PHASE 2
  final List<String> _symptomesDisponibles = [
    'Fièvre', 'Fatigue importante', 'Maux de tête', 'Nausées', 'Vomissements',
    'Douleurs abdominales', 'Douleurs musculaires', 'Douleurs articulaires',
    'Essoufflement', 'Toux', 'Éternuements', 'Éruptions cutanées', 'Vertiges',
    'Palpitations', 'Troubles du sommeil', 'Perte d\'appétit', 'Perte de poids',
    'Bouche sèche', 'Transpiration excessive', 'Frissons', 'Sensibilité à la lumière',
    'Bourdonnements d\'oreilles', 'Vision floue', 'Difficulté à avaler'
  ];

  final List<String> _localisationsDisponibles = [
    'Tête', 'Cou', 'Épaules', 'Dos', 'Poitrine', 'Abdomen', 'Bras', 'Mains',
    'Jambes', 'Pieds', 'Multiple', 'Général', 'Visage', 'Thorax', 'Bassin'
  ];

  final List<String> _dureesDisponibles = [
    'Quelques heures', '1-3 jours', '1 semaine', '2-3 semaines', '1 mois+',
    'Chronique (plusieurs mois)', 'Récurrent'
  ];

  // NOUVELLES LISTES PHASE 2
  final List<String> _specialitesDisponibles = [
    'Médecin généraliste', 'Cardiologue', 'Dermatologue', 'Gastro-entérologue',
    'Neurologue', 'Pneumologue', 'Rhumatologue', 'Gynécologue', 'Urologue',
    'Psychiatre', 'Pédiatre', 'Ophtalmologue', 'ORL', 'Endocrinologue'
  ];

  final List<String> _typesConsultation = [
    'présentiel', 'téléconsultation', 'les deux'
  ];

  final List<String> _budgetsDisponibles = [
    'standard', 'avec dépassement modéré', 'peu importe'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle Publication'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _showAideComplete,
          ),
        ],
      ),
      body: _buildStepper(), // REMPLACÉ PAR LE STEPPER
    );
  }

  // STEPPER POUR LA PHASE 2
  Widget _buildStepper() {
    return Stepper(
      currentStep: _currentStep,
      onStepContinue: _nextStep,
      onStepCancel: _previousStep,
      onStepTapped: (step) => setState(() => _currentStep = step),
      controlsBuilder: (context, details) {
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Row(
            children: [
              if (_currentStep > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: details.onStepCancel,
                    child: const Text('RETOUR'),
                  ),
                ),
              if (_currentStep > 0) const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: details.onStepContinue,
                  child: Text(_currentStep == 3 ? 'PUBLIER' : 'SUIVANT'),
                ),
              ),
            ],
          ),
        );
      },
      steps: [
        // ÉTAPE 1: SYMPTÔMES PRINCIPAUX
        Step(
          title: const Text('Symptômes'),
          subtitle: const Text('Décrivez vos symptômes'),
          content: _buildStepSymptomes(),
          isActive: _currentStep >= 0,
          state: _currentStep > 0 ? StepState.complete : StepState.indexed,
        ),

        // ÉTAPE 2: CONTEXTE MÉDICAL
        Step(
          title: const Text('Contexte'),
          subtitle: const Text('Informations médicales'),
          content: _buildStepContexte(),
          isActive: _currentStep >= 1,
          state: _currentStep > 1 ? StepState.complete : StepState.indexed,
        ),

        // ÉTAPE 3: RESSOURCES
        Step(
          title: const Text('Ressources'),
          subtitle: const Text('Photos et documents'),
          content: _buildStepRessources(),
          isActive: _currentStep >= 2,
          state: _currentStep > 2 ? StepState.complete : StepState.indexed,
        ),

        // ÉTAPE 4: PRÉFÉRENCES
        Step(
          title: const Text('Préférences'),
          subtitle: const Text('Options de consultation'),
          content: _buildStepPreferences(),
          isActive: _currentStep >= 3,
          state: StepState.indexed,
        ),
      ],
    );
  }




  // ÉTAPE 1: SYMPTÔMES PRINCIPAUX
  Widget _buildStepSymptomes() {
    return Column(
      children: [
        _buildSectionDescription(),
        const SizedBox(height: 20),
        _buildSectionSymptomes(),
        const SizedBox(height: 20),
        _buildSectionLocalisation(),
        const SizedBox(height: 20),
        _buildSectionIntensite(),
        const SizedBox(height: 20),
        _buildSectionDuree(),
      ],
    );
  }

  // ÉTAPE 2: CONTEXTE MÉDICAL
  Widget _buildStepContexte() {
    return Column(
      children: [
        // CONTEXTE MÉDICAL
        TextFormField(
          controller: _contexteController,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Contexte médical (antécédents, traitements, allergies...)',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 16),

        // MODE DE VIE
        TextFormField(
          controller: _modeVieController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Mode de vie (profession, habitudes, stress...)',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 16),

        // SPÉCIALITÉS CIBLES
        const Text(
          'Spécialités médicales recherchées:',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _specialitesDisponibles.map((specialite) {
            final isSelected = _specialitesSelectionnees.contains(specialite);
            return FilterChip(
              label: Text(specialite),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _specialitesSelectionnees.add(specialite);
                  } else {
                    _specialitesSelectionnees.remove(specialite);
                  }
                });
              },
              backgroundColor: Colors.grey[100],
              selectedColor: Colors.blue[100],
              checkmarkColor: Colors.blue,
            );
          }).toList(),
        ),
      ],
    );
  }

  // ÉTAPE 3: RESSOURCES MULTIMÉDIAS
  Widget _buildStepRessources() {
    return Column(
      children: [
        // UPLOAD DE PHOTOS
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📸 Photos médicales',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ajoutez des photos des zones concernées (max 3)',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 12),

                // GALERIE DE PHOTOS
                _buildGaleriePhotos(),

                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _ajouterPhoto,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Ajouter une photo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[50],
                    foregroundColor: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // UPLOAD DE DOCUMENTS
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📁 Documents médicaux',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Analyses, ordonnances, comptes-rendus...',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 12),

                // LISTE DES DOCUMENTS
                _buildListeDocuments(),

                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _ajouterDocument,
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Ajouter un document'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[50],
                    foregroundColor: Colors.green,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ÉTAPE 4: PRÉFÉRENCES
  Widget _buildStepPreferences() {
    return Column(
      children: [
        // TYPE DE CONSULTATION
        DropdownButtonFormField<String>(
          initialValue: _typeConsultation,
          items: _typesConsultation.map((type) {
            return DropdownMenuItem(
              value: type,
              child: Text(_capitalize(type)),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _typeConsultation = value!;
            });
          },
          decoration: const InputDecoration(
            labelText: 'Type de consultation préféré',
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 16),

        // BUDGET
        DropdownButtonFormField<String>(
          initialValue: _budget,
          items: _budgetsDisponibles.map((budget) {
            return DropdownMenuItem(
              value: budget,
              child: Text(_capitalize(budget)),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _budget = value!;
            });
          },
          decoration: const InputDecoration(
            labelText: 'Budget indicatif',
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 16),

        // ANONYMAT
        SwitchListTile(
          title: const Text('Publication anonyme'),
          subtitle: const Text('Votre nom ne sera pas visible'),
          value: _estAnonyme,
          onChanged: (value) {
            setState(() {
              _estAnonyme = value;
            });
          },
          secondary: const Icon(Icons.visibility_off),
        ),

        const SizedBox(height: 20),

        // RÉSUMÉ DE LA PUBLICATION
        Card(
          color: Colors.blue[50],
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📋 Résumé de votre publication',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('Symptômes: ${_symptomesSelectionnes.length}'),
                Text('Localisation: $_localisation'),
                Text('Intensité: $_intensite/10'),
                Text('Durée: $_duree'),
                Text('Spécialités cibles: ${_specialitesSelectionnees.length}'),
                Text('Photos: ${_photosUrls.length}'),
                Text('Documents: ${_documentsUrls.length}'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // GALERIE DE PHOTOS
  Widget _buildGaleriePhotos() {
    if (_photosUrls.isEmpty) {
      return const Center(
        child: Text(
          'Aucune photo ajoutée',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _photosUrls.length,
        itemBuilder: (context, index) {
          return Stack(
            children: [
              Container(
                width: 80,
                height: 80,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: NetworkImage(_photosUrls[index]),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => _supprimerPhoto(index),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 12, color: Colors.white),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // LISTE DES DOCUMENTS
  Widget _buildListeDocuments() {
    if (_documentsUrls.isEmpty) {
      return const Center(
        child: Text(
          'Aucun document ajouté',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      children: _documentsUrls.asMap().entries.map((entry) {
        final index = entry.key;
        final url = entry.value;
        return ListTile(
          leading: const Icon(Icons.description),
          title: Text('Document ${index + 1}'),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _supprimerDocument(index),
          ),
        );
      }).toList(),
    );
  }

  // MÉTHODES DES ÉTAPES
  void _nextStep() {
    if (_currentStep < 3) {
      if (_validerEtapeActuelle()) {
        setState(() => _currentStep++);
      }
    } else {
      _validerEtPublier();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  bool _validerEtapeActuelle() {
    switch (_currentStep) {
      case 0: // Symptômes
        if (_descriptionController.text.isEmpty) {
          _showMessage('Veuillez décrire vos symptômes');
          return false;
        }
        if (_descriptionController.text.length < 15) {
          _showMessage('Veuillez décrire vos symptômes plus en détail (min. 15 caractères)');
          return false;
        }
        if (_localisation.isEmpty) {
          _showMessage('Veuillez sélectionner une localisation');
          return false;
        }
        if (_duree.isEmpty) {
          _showMessage('Veuillez sélectionner la durée des symptômes');
          return false;
        }
        return true;

      case 1: // Contexte
      // Le contexte est optionnel
        return true;

      case 2: // Ressources
      // Les ressources sont optionnelles
        return true;

      case 3: // Préférences
        return true;

      default:
        return true;
    }
  }

  // MÉTHODES POUR LES PHOTOS ET DOCUMENTS (SIMULATION)
  void _ajouterPhoto() {
    // Simulation d'ajout de photo
    if (_photosUrls.length < 3) {
      setState(() {
        _photosUrls.add('https://picsum.photos/200/300?random=${_photosUrls.length}');
      });
      _showMessage('Photo ajoutée (${_photosUrls.length}/3)');
    } else {
      _showMessage('Maximum 3 photos autorisées');
    }
  }

  void _supprimerPhoto(int index) {
    setState(() {
      _photosUrls.removeAt(index);
    });
    _showMessage('Photo supprimée');
  }

  void _ajouterDocument() {
    // Simulation d'ajout de document
    setState(() {
      _documentsUrls.add('document_${_documentsUrls.length + 1}.pdf');
    });
    _showMessage('Document ajouté');
  }

  void _supprimerDocument(int index) {
    setState(() {
      _documentsUrls.removeAt(index);
    });
    _showMessage('Document supprimé');
  }

  // MÉTHODE POUR CAPITALIZER
  String _capitalize(String text) {
    return "${text[0].toUpperCase()}${text.substring(1).toLowerCase()}";
  }

  // ... GARDEZ TOUTES LES AUTRES MÉTHODES DE LA PHASE 1 ...

  // MÉTHODES EXISTANTES DE LA PHASE 1 (à conserver)
  Widget _buildEnTete() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.medical_services, color: Colors.blue, size: 24),
              SizedBox(width: 8),
              Text(
                'Partagez vos symptômes',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Décrivez ce que vous ressentez pour trouver le spécialiste adapté à votre situation.',
            style: TextStyle(color: Colors.blue[800]),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Description des symptômes *',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Décrivez en détail ce que vous ressentez, quand ça a commencé, comment ça évolue...',
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: _descriptionController,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText: 'Exemple: Depuis 3 jours, j\'ai une douleur lancinante dans le bas du dos qui empire quand je reste assis longtemps...',
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${_descriptionController.text.length} caractères',
          style: TextStyle(
            color: _descriptionController.text.length < 50 ? Colors.orange : Colors.green,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionSymptomes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Symptômes associés',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Cochez tous les symptômes que vous ressentez',
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _symptomesDisponibles.map((symptome) {
            final isSelected = _symptomesSelectionnes.contains(symptome);
            return FilterChip(
              label: Text(symptome),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _symptomesSelectionnes.add(symptome);
                  } else {
                    _symptomesSelectionnes.remove(symptome);
                  }
                });
              },
              backgroundColor: Colors.grey[100],
              selectedColor: Colors.blue[100],
              checkmarkColor: Colors.blue,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSectionLocalisation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Localisation principale',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Où se situe votre problème principal ?',
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _localisation.isNotEmpty ? _localisation : null,
          items: _localisationsDisponibles.map((localisation) {
            return DropdownMenuItem(
              value: localisation,
              child: Text(localisation),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _localisation = value!;
            });
          },
          decoration: InputDecoration(
            hintText: 'Sélectionnez une localisation',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionIntensite() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Intensité de la douleur/gêne',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Comment évalueriez-vous l\'intensité ?',
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            Text(
              '$_intensite/10',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 12),
            Slider(
              value: _intensite.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              onChanged: (value) {
                setState(() {
                  _intensite = value.round();
                });
              },
              activeColor: _getCouleurIntensite(),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Légère', style: TextStyle(fontSize: 12)),
                Text('Modérée', style: TextStyle(fontSize: 12)),
                Text('Sévère', style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionDuree() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Durée des symptômes',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Depuis combien de temps ressentez-vous ces symptômes ?',
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _duree.isNotEmpty ? _duree : null,
          items: _dureesDisponibles.map((duree) {
            return DropdownMenuItem(
              value: duree,
              child: Text(duree),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _duree = value!;
            });
          },
          decoration: InputDecoration(
            hintText: 'Sélectionnez la durée',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionAnonymat() {
    return Row(
      children: [
        Checkbox(
          value: _estAnonyme,
          onChanged: (value) {
            setState(() {
              _estAnonyme = value!;
            });
          },
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Publication anonyme',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Text(
                'Votre nom ne sera pas visible par les médecins',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getCouleurIntensite() {
    if (_intensite <= 3) return Colors.green;
    if (_intensite <= 6) return Colors.orange;
    return Colors.red;
  }

  void _validerEtPublier() {
    if (_descriptionController.text.isEmpty) {
      _showMessage('Veuillez décrire vos symptômes');
      return;
    }

    if (_descriptionController.text.length < 25) {
      _showMessage('Veuillez décrire vos symptômes plus en détail (min. 50 caractères)');
      return;
    }

    if (_localisation.isEmpty) {
      _showMessage('Veuillez sélectionner une localisation');
      return;
    }

    if (_duree.isEmpty) {
      _showMessage('Veuillez sélectionner la durée des symptômes');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // CRÉATION DE LA PUBLICATION AVEC TOUS LES CHAMPS
    final publication = Publication(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: FirebaseAuth.instance.currentUser!.uid,
      description: _descriptionController.text,
      symptomes: _symptomesSelectionnes,
      localisation: _localisation,
      intensite: _intensite,
      duree: _duree,
      dateCreation: DateTime.now(),
      estAnonyme: _estAnonyme,
      statut: 'publié',
      photosUrls: _photosUrls,
      documentsUrls: _documentsUrls,
      contexteMedical: _contexteController.text.isEmpty ? null : _contexteController.text,
      modeVie: _modeVieController.text.isEmpty ? null : _modeVieController.text,
      typeConsultation: _typeConsultation,
      budget: _budget,
      specialitesCibles: _specialitesSelectionnees.isEmpty ? null : _specialitesSelectionnees,
    );

    // SAUVEGARDE DANS FIRESTORE
    PublicationService().creerPublication(publication).then((_) {
      setState(() {
        _isLoading = false;
      });
      _showConfirmation();
    }).catchError((error) {
      setState(() {
        _isLoading = false;
      });
      _showMessage('Erreur lors de la publication: $error');
    });
  }

  void _showAideComplete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Guide de Publication Complète'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text('📋 Étape 1: Symptômes'),
              Text('• Décrivez précisément ce que vous ressentez'),
              Text('• Sélectionnez tous les symptômes concernés'),
              Text('• Indiquez la localisation exacte'),
              SizedBox(height: 8),
              Text('🏥 Étape 2: Contexte médical'),
              Text('• Antécédents, traitements, allergies'),
              Text('• Mode de vie et habitudes'),
              Text('• Spécialités médicales recherchées'),
              SizedBox(height: 8),
              Text('📸 Étape 3: Ressources'),
              Text('• Photos des zones concernées'),
              Text('• Documents médicaux récents'),
              SizedBox(height: 8),
              Text('⚙️ Étape 4: Préférences'),
              Text('• Type de consultation souhaité'),
              Text('• Budget indicatif'),
              Text('• Paramètres de confidentialité'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Compris'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Publication envoyée !'),
        content: const Text('Votre publication a été envoyée et sera visible par les médecins correspondant à vos symptômes.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Fermer la dialog
              Navigator.pop(context); // Retour à la page précédente
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );



  }



  @override
  void dispose() {
    _descriptionController.dispose();
    _contexteController.dispose();
    _modeVieController.dispose();
    super.dispose();
  }
}