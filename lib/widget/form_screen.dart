import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../controleur/centre_controller.dart';
import '../model/region_model.dart';
import '../model/province_model.dart';
import '../model/commune_model.dart';
import 'custom_widgets.dart';

class FormScreen extends StatefulWidget {
  final CentreController controller;

  const FormScreen({super.key, required this.controller});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 4;
  final _stepFormKeys = List.generate(4, (_) => GlobalKey<FormState>());
  // Controllers for text fields
  final TextEditingController _collectorNameController =
      TextEditingController();
  final TextEditingController _collectionDateController =
      TextEditingController();
  final TextEditingController _centerNameController = TextEditingController();
  final TextEditingController _neighborhoodController = TextEditingController();

  final TextEditingController _roomCountController = TextEditingController();
  final TextEditingController _officeCountController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();

  final TextEditingController _moovDownController = TextEditingController();
  final TextEditingController _moovUpController = TextEditingController();
  final TextEditingController _orangeDownController = TextEditingController();
  final TextEditingController _orangeUpController = TextEditingController();
  final TextEditingController _telecelDownController = TextEditingController();
  final TextEditingController _telecelUpController = TextEditingController();

  final TextEditingController _languagesController = TextEditingController();
  final TextEditingController _observationsController = TextEditingController();
  final TextEditingController _buildingTypeOtherController =
      TextEditingController();
  final TextEditingController _specificGroupsOtherController =
      TextEditingController();

  // Radio button states
  String _accessRoadsPracticable = 'Oui';
  String _secureOpenings = 'Oui';
  String _guardSecurity = 'Oui';
  String _keepEquipmentAtNight = 'Oui';
  String _outdoorSpaceAvailable = 'Oui';
  String _toiletsAvailable = 'Oui';
  String _electricitySonabel = 'Oui';
  String _resinaInterconnected = 'Oui';

  // Dropdown states
  String _buildingType = 'Salle municipale';
  final List<String> _buildingTypes = [
    'Salle municipale',
    'Préfecture',
    'École primaire',
    'Lycée/Collège',
    'Centre communautaire',
    'Maison des jeunes',
    'Maison de la femme',
    'Tente humanitaire',
    'Université',
    'Bâtiment administratif',
    'Salle de conférence',
    'Autre',
  ];

  // Specific groups multi-select
  final List<String> _groupOptions = [
    'Déplacés internes',
    'Néant',
    'Réfugiés',
    'Autres',
  ];
  final List<String> _selectedGroups = [];
  bool _d1HasError = false;

  int? _lastEditingId;

  @override
  void initState() {
    super.initState();
    _collectionDateController.text = DateTime.now().toString().split(' ')[0];
    widget.controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (widget.controller.editingCentreId != _lastEditingId) {
      _lastEditingId = widget.controller.editingCentreId;
      if (_lastEditingId != null) {
        _populateFieldsFromController();
      } else {
        // Reset form completely if editing is cancelled
        _resetLocalState();
      }
    }
  }

  void _resetLocalState() {
    _formKey.currentState?.reset();
    _buildingType = 'Salle municipale';
    _accessRoadsPracticable = 'Oui';
    _secureOpenings = 'Oui';
    _guardSecurity = 'Oui';
    _keepEquipmentAtNight = 'Oui';
    _outdoorSpaceAvailable = 'Oui';
    _toiletsAvailable = 'Oui';
    _electricitySonabel = 'Oui';
    _resinaInterconnected = 'Oui';
    _selectedGroups.clear();
    _d1HasError = false;
    _buildingTypeOtherController.clear();
    _specificGroupsOtherController.clear();
    setState(() {});
  }

  void _populateFieldsFromController() {
    final id = widget.controller.editingCentreId;
    if (id == null) return;

    try {
      final centre = widget.controller.localCentres.firstWhere(
        (c) => c.id == id,
      );

      _collectorNameController.text = centre.collectorName;
      _collectionDateController.text = centre.collectionDate;
      _centerNameController.text = centre.centerName;
      _neighborhoodController.text = centre.neighborhood;

      _accessRoadsPracticable = centre.accessRoadsPracticable;

      if (centre.buildingType.startsWith('Autre:')) {
        _buildingType = 'Autre';
        _buildingTypeOtherController.text = centre.buildingType
            .replaceFirst('Autre:', '')
            .trim();
      } else {
        _buildingType = centre.buildingType;
        _buildingTypeOtherController.clear();
      }

      _roomCountController.text = centre.roomCount.toString();
      _officeCountController.text = centre.officeCountPerRoom.toString();
      _areaController.text = centre.approximateArea.toString();
      _capacityController.text = centre.seatingCapacity.toString();

      _secureOpenings = centre.secureOpenings;
      _guardSecurity = centre.guardSecurity;
      _keepEquipmentAtNight = centre.keepEquipmentAtNight;
      _outdoorSpaceAvailable = centre.outdoorSpaceAvailable;
      _toiletsAvailable = centre.toiletsAvailable;
      _electricitySonabel = centre.electricitySonabel;
      _resinaInterconnected = centre.resinaInterconnected;

      _moovDownController.text = centre.internetMoovDown?.toString() ?? '';
      _moovUpController.text = centre.internetMoovUp?.toString() ?? '';
      _orangeDownController.text = centre.internetOrangeDown?.toString() ?? '';
      _orangeUpController.text = centre.internetOrangeUp?.toString() ?? '';
      _telecelDownController.text =
          centre.internetTelecelDown?.toString() ?? '';
      _telecelUpController.text = centre.internetTelecelUp?.toString() ?? '';

      _selectedGroups.clear();
      _specificGroupsOtherController.clear();
      for (var g in centre.specificGroups) {
        if (g.startsWith('Autres:')) {
          _selectedGroups.add('Autres');
          _specificGroupsOtherController.text = g
              .replaceFirst('Autres:', '')
              .trim();
        } else {
          _selectedGroups.add(g);
        }
      }

      _languagesController.text = centre.dominantLocalLanguages;
      _observationsController.text = centre.specialObservations;

      setState(() {});
    } catch (e) {
      debugPrint('Error populating fields: $e');
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _collectorNameController.dispose();
    _collectionDateController.dispose();
    _centerNameController.dispose();
    _neighborhoodController.dispose();
    _roomCountController.dispose();
    _officeCountController.dispose();
    _areaController.dispose();
    _capacityController.dispose();
    _moovDownController.dispose();
    _moovUpController.dispose();
    _orangeDownController.dispose();
    _orangeUpController.dispose();
    _telecelDownController.dispose();
    _telecelUpController.dispose();
    _languagesController.dispose();
    _observationsController.dispose();
    _buildingTypeOtherController.dispose();
    _specificGroupsOtherController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  bool _validateStep1gps() {
    final form = _stepFormKeys[0].currentState;
    if (form == null) return false;

    // Valider les champs du formulaire
    if (!form.validate()) return false;

    // Valider le GPS
    if (!widget.controller.hasValidGps) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez capturer les coordonnées GPS (champ obligatoire)',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return false;
    }

    return true;
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1E3A8A),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _collectionDateController.text = picked.toString().split(' ')[0];
      });
    }
  }

  String? _validateInternetSpeedPair({
    required String? value,
    required TextEditingController otherController,
    required String currentLabel,
    required String otherLabel,
  }) {
    final current = value?.trim() ?? '';
    final other = otherController.text.trim();

    if (current.isEmpty && other.isEmpty) {
      return null;
    }
    if (current.isEmpty) {
      return 'Veuillez renseigner $currentLabel ou laisser les deux vides.';
    }
    if (other.isEmpty) {
      return 'Veuillez renseigner $otherLabel ou laisser les deux vides.';
    }
    if (double.tryParse(current) == null) {
      return 'Entrez un nombre décimal valide.';
    }
    return null;
  }
  // validation de la photo du centre----------------------

  String? _validatePhotos() {
    if (widget.controller.centerPhoto1 == null) {
      return 'La photo 1 est obligatoire';
    }
    if (widget.controller.centerPhoto2 == null) {
      return 'La photo 2 est obligatoire';
    }
    return null;
  }

  //void _nextStep() {
  // if (_currentStep < _totalSteps - 1) {
  //  setState(() {
  //   _currentStep++;
  //  });
  // _pageController.animateToPage(
  // _currentStep,
  // duration: const Duration(milliseconds: 350),
  //  curve: Curves.easeInOut,
  //  );
  // }
  //}

  void _nextStep() {
    // Validation spéciale pour l'étape 1 avec GPS
    if (_currentStep == 0) {
      if (!_validateStep1gps()) {
        return;
      }
    } else if (_currentStep == 3) {
      // Validation de l'étape 4 avec vérification de D.1
      final formValid =
          _stepFormKeys[_currentStep].currentState?.validate() ?? false;
      final d1Valid = _selectedGroups.isNotEmpty;
      setState(() {
        _d1HasError = !d1Valid;
      });
      if (!formValid || !d1Valid) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Veuillez remplir tous les champs requis de cette étape.',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }
    } else if (_stepFormKeys[_currentStep].currentState?.validate() ?? false) {
      // Validation normale pour les autres étapes
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez remplir tous les champs requis de cette étape.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _currentStep++;
      });
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _showImagePickerOptions(int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Photo du Centre',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A8A),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _pickerOptionButton(
                    icon: Icons.camera_alt,
                    label: 'Appareil photo',
                    onTap: () {
                      Navigator.pop(context);
                      widget.controller.pickImage(
                        ImageSource.camera,
                        index: index,
                      );
                    },
                  ),
                  _pickerOptionButton(
                    icon: Icons.photo_library,
                    label: 'Galerie',
                    onTap: () {
                      Navigator.pop(context);
                      widget.controller.pickImage(
                        ImageSource.gallery,
                        index: index,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _pickerOptionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E3A8A).withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF1E3A8A), size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  /*void _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez remplir correctement tous les champs obligatoires.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }*/

  void _submitForm() async {
    // Vérification des photos obligatoires - NOUVEAU CODE
    final photoError = _validatePhotos();
    if (photoError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$photoError. Veuillez ajouter les deux photos.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      // Revenir à l'étape 4 si nécessaire
      if (_currentStep != 3) {
        setState(() {
          _currentStep = 3;
        });
        _pageController.jumpToPage(3);
      }
      return;
    }

    // VÉRIFICATION D.1 OBLIGATOIRE
    if (_selectedGroups.isEmpty) {
      setState(() {
        _d1HasError = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'D.1 : Veuillez sélectionner au moins un groupe spécifique.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // VÉRIFICATION GPS OBLIGATOIRE
    if (!widget.controller.hasValidGps) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Les coordonnées GPS sont obligatoires. Veuillez cliquer sur "Obtenir ma position GPS".',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      // Rediriger vers l'étape 1
      if (_currentStep != 0) {
        setState(() {
          _currentStep = 0;
        });
        _pageController.jumpToPage(0);
      }
      return;
    }

    // FIN DU NOUVEAU CODE - Le reste reste identique
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez remplir correctement tous les champs obligatoires.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (widget.controller.selectedRegion == null ||
        widget.controller.selectedProvince == null ||
        widget.controller.selectedCommune == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez sélectionner la Région, Province et Commune.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (widget.controller.latitude == 0.0 &&
        widget.controller.longitude == 0.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez obtenir les coordonnées GPS du centre.'),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    final success = await widget.controller.saveCentreLocally(
      collectorName: _collectorNameController.text,
      collectionDate: _collectionDateController.text,
      centerName: _centerNameController.text,
      neighborhood: _neighborhoodController.text,
      accessRoadsPracticable: _accessRoadsPracticable,
      buildingType:
          _buildingType == 'Autre' &&
              _buildingTypeOtherController.text.isNotEmpty
          ? 'Autre: ${_buildingTypeOtherController.text}'
          : _buildingType,
      roomCount: int.tryParse(_roomCountController.text) ?? 0,
      officeCountPerRoom: int.tryParse(_officeCountController.text) ?? 0,
      approximateArea: double.tryParse(_areaController.text) ?? 0.0,
      seatingCapacity: int.tryParse(_capacityController.text) ?? 0,
      secureOpenings: _secureOpenings,
      guardSecurity: _guardSecurity,
      keepEquipmentAtNight: _keepEquipmentAtNight,
      outdoorSpaceAvailable: _outdoorSpaceAvailable,
      toiletsAvailable: _toiletsAvailable,
      electricitySonabel: _electricitySonabel,
      resinaInterconnected: _resinaInterconnected,
      internetMoovDown: double.tryParse(_moovDownController.text),
      internetMoovUp: double.tryParse(_moovUpController.text),
      internetOrangeDown: double.tryParse(_orangeDownController.text),
      internetOrangeUp: double.tryParse(_orangeUpController.text),
      internetTelecelDown: double.tryParse(_telecelDownController.text),
      internetTelecelUp: double.tryParse(_telecelUpController.text),
      specificGroups: _selectedGroups
          .map(
            (g) =>
                g == 'Autres' && _specificGroupsOtherController.text.isNotEmpty
                ? 'Autres: ${_specificGroupsOtherController.text}'
                : g,
          )
          .toList(),
      dominantLocalLanguages: _languagesController.text,
      specialObservations: _observationsController.text,
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Échec de l'enregistrement. Si une synchronisation est en cours, "
            'réessayez ensuite ; un centre déjà synchronisé ne peut plus être modifié.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Formulaire enregistré avec succès localement !'),
          backgroundColor: Colors.green,
        ),
      );
      // Reset form variables
      _collectorNameController.clear();
      _centerNameController.clear();
      _neighborhoodController.clear();
      _roomCountController.clear();
      _officeCountController.clear();
      _areaController.clear();
      _capacityController.clear();
      _moovDownController.clear();
      _moovUpController.clear();
      _orangeDownController.clear();
      _orangeUpController.clear();
      _telecelDownController.clear();
      _telecelUpController.clear();
      _languagesController.clear();
      _observationsController.clear();
      _buildingTypeOtherController.clear();
      _specificGroupsOtherController.clear();
      _selectedGroups.clear();
      _lastEditingId = null;
      _resetLocalState();
      _collectionDateController.text = DateTime.now().toString().split(' ')[0];

      setState(() {
        _currentStep = 0;
      });
      _pageController.jumpToPage(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          _buildProgressIndicator(),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStep1(),
                _buildStep2(),
                _buildStep3(),
                _buildStep4(),
              ],
            ),
          ),
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            offset: const Offset(0, 4),
            blurRadius: 8,
          ),
        ],
      ),

      /* child: Row(
        children: List.generate(_totalSteps, (index) {
          final isCompleted = index < _currentStep;
          final isCurrent = index == _currentStep;
          return Expanded(
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? Colors.green
                        : (isCurrent
                              ? const Color(0xFF1E3A8A)
                              : Colors.grey.shade300),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: isCurrent || isCompleted
                                  ? Colors.white
                                  : Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                  ),
                ),
                if (index < _totalSteps - 1)
                  Expanded(
                    child: Container(
                      height: 3,
                      color: isCompleted ? Colors.green : Colors.grey.shade300,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),*/
      child: Row(
        children: List.generate(_totalSteps, (index) {
          final isCompleted = index < _currentStep;
          final isCurrent = index == _currentStep;
          // NOUVEAU - Vérifier si l'étape 4 a des photos
          final hasPhotosError = index == 3 && _validatePhotos() != null;

          return Expanded(
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? Colors.green
                        : (isCurrent
                              ? (hasPhotosError
                                    ? Colors.red
                                    : const Color(0xFF1E3A8A)) // MODIFIÉ
                              : Colors.grey.shade300),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: isCurrent || isCompleted
                                  ? Colors.white
                                  : Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                  ),
                ),
                if (index < _totalSteps - 1)
                  Expanded(
                    child: Container(
                      height: 3,
                      color: isCompleted ? Colors.green : Colors.grey.shade300,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            offset: const Offset(0, -4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            ElevatedButton.icon(
              onPressed: _previousStep,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Retour'),
              style: ElevatedButton.styleFrom(
                foregroundColor: const Color(0xFF1E3A8A),
                backgroundColor: Colors.white,
                elevation: 0,
                side: const BorderSide(color: Color(0xFF1E3A8A)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
            )
          else
            const SizedBox(),
          ElevatedButton(
            onPressed: _currentStep == _totalSteps - 1
                ? _submitForm
                : _nextStep,
            style: ElevatedButton.styleFrom(
              backgroundColor: _currentStep == _totalSteps - 1
                  ? Colors.green
                  : const Color(0xFF1E3A8A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              elevation: 2,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _currentStep == _totalSteps - 1
                      ? 'Enregistrer localement'
                      : 'Suivant',
                ),
                const SizedBox(width: 8),
                Icon(
                  _currentStep == _totalSteps - 1
                      ? Icons.save
                      : Icons.arrow_forward,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- STEPS ---

  // STEP 1: Identification & Localisation
  Widget _buildStep1() {
    return Form(
      key: _stepFormKeys[0],
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomCard(
                  child: Column(
                    children: [
                      Text(
                        "NB: les champs obligatoires sont marqués d'un astérisque (*)",
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 12,
                        ),
                      ),
                      const SectionHeader(
                        title: "A. Identification du Collecteur",
                        icon: Icons.person,
                      ),
                      const SizedBox(height: 20),
                      CustomTextField(
                        label: "A.1 Nom et prénom",
                        hint: "Entrez votre nom complet",
                        icon: Icons.badge_outlined,
                        controller: _collectorNameController,
                        validator: (value) =>
                            value!.isEmpty ? 'Ce champ est requis' : null,
                      ),
                      CustomTextField(
                        label: "A.2 Date de collecte",
                        icon: Icons.calendar_today,
                        controller: _collectionDateController,
                        readOnly: true,

                        validator: (value) =>
                            value!.isEmpty ? 'Ce champ est requis' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                CustomCard(
                  child: Column(
                    children: [
                      const SectionHeader(
                        title: "B. Localisation du Centre",
                        icon: Icons.location_on,
                      ),
                      const SizedBox(height: 20),
                      CustomTextField(
                        label: "B.1 Nom du centre",
                        hint: "Ex: École Centre A",
                        icon: Icons.school_outlined,
                        controller: _centerNameController,
                        validator: (value) =>
                            value!.isEmpty ? 'Ce champ est requis' : null,
                      ),
                      CustomDropdownField<RegionModel>(
                        label: "B.2 Région",
                        icon: Icons.map,
                        value: widget.controller.selectedRegion,
                        hint: "Sélectionner une région",
                        items: widget.controller.regions.map((region) {
                          return DropdownMenuItem(
                            value: region,
                            child: Text(region.name.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: widget.controller.onRegionChanged,
                        validator: (value) =>
                            value == null ? 'Ce champ est requis' : null,
                      ),
                      CustomDropdownField<ProvinceModel>(
                        label: "B.3 Province",
                        icon: Icons.map_outlined,
                        value: widget.controller.selectedProvince,
                        hint: widget.controller.selectedRegion == null
                            ? "Choisissez d'abord une région"
                            : "Sélectionner une province",
                        items: widget.controller.provinces.map((province) {
                          return DropdownMenuItem(
                            value: province,
                            child: Text(province.name.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: widget.controller.onProvinceChanged,
                        validator: (value) =>
                            value == null ? 'Ce champ est requis' : null,
                      ),
                      CustomDropdownField<CommuneModel>(
                        label: "B.4 Commune",
                        icon: Icons.location_city,
                        value: widget.controller.selectedCommune,
                        hint: widget.controller.selectedProvince == null
                            ? "Choisissez d'abord une province"
                            : "Sélectionner une commune",
                        items: widget.controller.communes.map((commune) {
                          return DropdownMenuItem(
                            value: commune,
                            child: Text(commune.name.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: widget.controller.onCommuneChanged,
                        validator: (value) =>
                            value == null ? 'Ce champ est requis' : null,
                      ),
                      CustomTextField(
                        label: "B.5 Village/Secteur/Quartier",
                        hint: "Entrez le quartier ou village",
                        icon: Icons.home_work_outlined,
                        controller: _neighborhoodController,
                        validator: (value) =>
                            value!.isEmpty ? 'Ce champ est requis' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                CustomCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(
                        title: "B.6 Coordonnées GPS",
                        icon: Icons.gps_fixed,
                        suffix: const Text(
                          " *",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      widget.controller.isFetchingGps
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Latitude: ${widget.controller.latitude.toStringAsFixed(6)} °",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  "Longitude: ${widget.controller.longitude.toStringAsFixed(6)} °",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  "Altitude: ${widget.controller.altitude.toStringAsFixed(1)} m",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  "Précision: ${widget.controller.precision.toStringAsFixed(1)} m",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () async {
                          try {
                            await widget.controller.getGpsLocation();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Coordonnées GPS capturées avec succès.",
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Erreur GPS: $e"),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.my_location),
                        label: const Text("Obtenir ma position GPS"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A8A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 20),
                      RadioOptionField(
                        label:
                            "B.7 Les voies d'accès au centre sont-elles praticables ?",
                        groupValue: _accessRoadsPracticable,
                        options: const ['Oui', 'Non'],
                        onChanged: (val) {
                          setState(() {
                            _accessRoadsPracticable = val;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // STEP 2: Caractéristiques de l'Infrastructure
  Widget _buildStep2() {
    return Form(
      key: _stepFormKeys[1],
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CustomCard(
              child: Column(
                children: [
                  const SectionHeader(
                    title: "C. Infrastructures du Centre (1/2)",
                    icon: Icons.domain,
                  ),
                  const SizedBox(height: 20),
                  CustomDropdownField<String>(
                    label: "C.1 Type de bâtiment proposé",
                    icon: Icons.corporate_fare,
                    value: _buildingType,
                    items: _buildingTypes.map((type) {
                      return DropdownMenuItem(value: type, child: Text(type));
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _buildingType = val ?? 'Salle municipale';
                      });
                    },
                  ),
                  if (_buildingType == 'Autre') ...[
                    CustomTextField(
                      label: "C.1 Précisez le type de bâtiment",
                      hint: "Ex: Tente prêtée",
                      icon: Icons.corporate_fare,
                      controller: _buildingTypeOtherController,
                      validator: (value) => value!.isEmpty
                          ? 'Veuillez préciser le type de bâtiment'
                          : null,
                    ),
                  ],
                  CustomTextField(
                    label: "C.2 Nombre de salles utilisables",
                    hint: "Ex: 2",
                    icon: Icons.meeting_room_outlined,
                    controller: _roomCountController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value!.isEmpty) return 'Requis';
                      if (int.tryParse(value) == null)
                        return 'Entrez un nombre entier';
                      return null;
                    },
                  ),
                  CustomTextField(
                    label: "C.3 Nombre de bureaux d'enregistrement par salle",
                    hint: "Ex: 1",
                    icon: Icons.desk_outlined,
                    controller: _officeCountController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value!.isEmpty) return 'Requis';
                      if (int.tryParse(value) == null)
                        return 'Entrez un nombre entier';
                      return null;
                    },
                  ),
                  CustomTextField(
                    label: "C.4 Superficie approximative par salle (m²)",
                    hint: "Ex: 45.5",
                    icon: Icons.square_foot,
                    controller: _areaController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value!.isEmpty) return 'Requis';
                      if (double.tryParse(value) == null)
                        return 'Entrez un nombre décimal';
                      return null;
                    },
                  ),
                  CustomTextField(
                    label:
                        "C.5 Capacité (nombre de places assises) dans une salle",
                    hint: "Ex: 30",
                    icon: Icons.airline_seat_recline_normal,
                    controller: _capacityController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value!.isEmpty) return 'Requis';
                      if (int.tryParse(value) == null)
                        return 'Entrez un nombre entier';
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CustomCard(
              child: Column(
                children: [
                  const SectionHeader(
                    title: "Sécurité & Commodités",
                    icon: Icons.security,
                  ),
                  const SizedBox(height: 20),
                  RadioOptionField(
                    label:
                        "C.6 Le local comporte-t-il des ouvertures sécurisées ?",
                    groupValue: _secureOpenings,
                    options: const ['Oui', 'Non'],
                    onChanged: (val) => setState(() => _secureOpenings = val),
                  ),
                  RadioOptionField(
                    label:
                        "C.7 La sécurité du local est-elle assurée par un gardien ou un vigile ?",
                    groupValue: _guardSecurity,
                    options: const ['Oui', 'Non'],
                    onChanged: (val) => setState(() => _guardSecurity = val),
                  ),
                  RadioOptionField(
                    label:
                        "C.8 Les équipements peuvent-ils être gardés la nuit dans le local ?",
                    groupValue: _keepEquipmentAtNight,
                    options: const ['Oui', 'Non'],
                    onChanged: (val) =>
                        setState(() => _keepEquipmentAtNight = val),
                  ),
                  RadioOptionField(
                    label: "C.9 Espace extérieur disponible",
                    groupValue: _outdoorSpaceAvailable,
                    options: const ['Oui', 'Non'],
                    onChanged: (val) =>
                        setState(() => _outdoorSpaceAvailable = val),
                  ),
                  RadioOptionField(
                    label: "C.10 Sanitaires disponibles",
                    groupValue: _toiletsAvailable,
                    options: const ['Oui', 'Non'],
                    onChanged: (val) => setState(() => _toiletsAvailable = val),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // STEP 3: Connectivité & Services
  Widget _buildStep3() {
    return Form(
      key: _stepFormKeys[2],
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CustomCard(
              child: Column(
                children: [
                  const SectionHeader(
                    title: "C. Infrastructures (2/2)",
                    icon: Icons.electrical_services,
                  ),
                  const SizedBox(height: 20),
                  RadioOptionField(
                    label: "C.11 Électricité (SONABEL)",
                    groupValue: _electricitySonabel,
                    options: const ['Oui', 'Non'],
                    onChanged: (val) =>
                        setState(() => _electricitySonabel = val),
                  ),
                  RadioOptionField(
                    label: "C.12 Centre interconnecté au RESINA",
                    groupValue: _resinaInterconnected,
                    options: const ['Oui', 'Non'],
                    onChanged: (val) =>
                        setState(() => _resinaInterconnected = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: "C.13 Connectivité Internet",
                    icon: Icons.wifi,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "Veuillez renseigner les débits mesurés (en Mbps) si disponibles ; sinon, laissez les champs vides.",
                    style: TextStyle(
                      fontSize: 13,
                      color: const Color.fromARGB(137, 225, 35, 35),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // MOOV
                  const Text(
                    "Opérateur MOOV",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                  const Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: "Débit descendant (Mbps)",
                          hint: "ex: 5.5",
                          icon: Icons.download,
                          controller: _moovDownController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) => _validateInternetSpeedPair(
                            value: value,
                            otherController: _moovUpController,
                            currentLabel: "le débit descendant",
                            otherLabel: "le débit montant",
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: "Débit montant (Mbps)",
                          hint: "ex: 2.0",
                          icon: Icons.upload,
                          controller: _moovUpController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) => _validateInternetSpeedPair(
                            value: value,
                            otherController: _moovDownController,
                            currentLabel: "le débit montant",
                            otherLabel: "le débit descendant",
                          ),
                        ),
                      ),
                    ],
                  ),

                  // ORANGE
                  const Text(
                    "Opérateur ORANGE",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                  const Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: "Débit descendant (Mbps)",
                          hint: "ex: 3.2",
                          icon: Icons.download,
                          controller: _orangeDownController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) => _validateInternetSpeedPair(
                            value: value,
                            otherController: _orangeUpController,
                            currentLabel: "le débit descendant",
                            otherLabel: "le débit montant",
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: "Débit montant (Mbps)",
                          hint: "ex: 1.5",
                          icon: Icons.upload,
                          controller: _orangeUpController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) => _validateInternetSpeedPair(
                            value: value,
                            otherController: _orangeDownController,
                            currentLabel: "le débit montant",
                            otherLabel: "le débit descendant",
                          ),
                        ),
                      ),
                    ],
                  ),

                  // TELECEL
                  const Text(
                    "Opérateur TÉLÉCEL",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                  const Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: "Débit descendant (Mbps)",
                          hint: "ex: 5.5",
                          icon: Icons.download,
                          controller: _telecelDownController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) => _validateInternetSpeedPair(
                            value: value,
                            otherController: _telecelUpController,
                            currentLabel: "le débit descendant",
                            otherLabel: "le débit montant",
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: "Débit montant (Mbps)",
                          hint: "ex: 2.0",
                          icon: Icons.upload,
                          controller: _telecelUpController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) => _validateInternetSpeedPair(
                            value: value,
                            otherController: _telecelDownController,
                            currentLabel: "le débit montant",
                            otherLabel: "le débit descendant",
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // STEP 4: Population & Annexes
  Widget _buildStep4() {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      title: "D. Population et Langues",
                      icon: Icons.people_outline,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Text(
                          "D.1 Groupes spécifiques présents",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Text(
                          " *",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 4.0,
                      children: _groupOptions.map((group) {
                        final isSelected = _selectedGroups.contains(group);
                        return FilterChip(
                          label: Text(group),
                          selected: isSelected,

                          selectedColor: const Color(
                            0xFF1E3A8A,
                          ).withOpacity(0.15),
                          checkmarkColor: const Color(0xFF1E3A8A),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? const Color(0xFF1E3A8A)
                                : Colors.black87,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),

                          // onSelected:
                          // (selected) {
                          //  setState(() {
                          //  if (selected) {
                          //  _selectedGroups.add(group);
                          //  } else {
                          // _selectedGroups.remove(group);
                          //   }
                          //});
                          // },
                          onSelected: (selected) {
                            setState(() {
                              if (selected && group == 'Néant') {
                                // Si on clique sur Néant, vider les autres et ajouter Néant
                                _selectedGroups.clear();
                                _selectedGroups.add('Néant');
                              } else if (selected &&
                                  _selectedGroups.contains('Néant')) {
                                // Si Néant est déjà sélectionné et on clique sur un autre, retirer Néant
                                _selectedGroups.remove('Néant');
                                _selectedGroups.add(group);
                              } else if (selected) {
                                // Sélection normale
                                _selectedGroups.add(group);
                              } else {
                                // Déselection normale
                                _selectedGroups.remove(group);
                              }
                              // Effacer l'erreur dès qu'une sélection est faite
                              if (_selectedGroups.isNotEmpty) {
                                _d1HasError = false;
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    if (_d1HasError) ...
                      [
                        const SizedBox(height: 6),
                        const Text(
                          'Veuillez sélectionner au moins un groupe',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    const SizedBox(height: 16),
                    if (_selectedGroups.contains('Autres')) ...[
                      CustomTextField(
                        label: "D.1 Précisez les autres groupes",
                        hint: "Ex: Nomades ,autre groupe spécifique, etc.",
                        icon: Icons.people_outline,
                        controller: _specificGroupsOtherController,
                        validator: (value) => value!.isEmpty
                            ? 'Veuillez préciser les autres groupes'
                            : null,
                      ),
                    ],
                    CustomTextField(
                      label: "D.2 Langues locales dominantes",
                      hint: "Ex: Mooré, Dioula, Fulfuldé",
                      icon: Icons.translate,
                      controller: _languagesController,
                      validator: (value) =>
                          value!.isEmpty ? 'Ce champ est requis' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionHeader(
                      title: "E. Observations & Annexes",
                      icon: Icons.description_outlined,
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      label: "E1. Observations particulières",
                      hint:
                          "Renseignez d'éventuelles observations ou remarques sur l'état général du centre...",
                      icon: Icons.edit_note,
                      controller: _observationsController,
                      maxLines: 3,
                      validator: (value) =>
                          value!.isEmpty ? 'Ce champ est requis' : null,
                    ),
                    /* const SizedBox(height: 10),
                    const Text(
                      "E2.Photo du Centre (Obligatoire)",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _showImagePickerOptions(0),
                            child: Container(
                              height: 180,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(
                                    0xFF1E3A8A,
                                  ).withOpacity(0.3),
                                  style: BorderStyle.solid,
                                ),
                              ),
                              child: widget.controller.centerPhoto1 == null
                                  ? Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_a_photo_outlined,
                                          color: const Color(
                                            0xFF1E3A8A,
                                          ).withOpacity(0.7),
                                          size: 42,
                                        ),
                                        const SizedBox(height: 10),
                                        const Text(
                                          "Prendre ou choisir une photo (1)",
                                          style: TextStyle(
                                            color: Color(0xFF1E3A8A),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "Taille maximale conseillée: 10 Mo",
                                          style: TextStyle(
                                            color: Colors.grey.shade500,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    )
                                  : ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Image.file(
                                            widget.controller.centerPhoto1!,
                                            fit: BoxFit.cover,
                                          ),
                                          Container(
                                            color: Colors.black.withOpacity(
                                              0.25,
                                            ),
                                          ),
                                          const Positioned(
                                            top: 8,
                                            right: 8,
                                            child: CircleAvatar(
                                              backgroundColor: Colors.white,
                                              child: Icon(
                                                Icons.edit,
                                                color: Color(0xFF1E3A8A),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _showImagePickerOptions(1),
                            child: Container(
                              height: 180,
                              margin: const EdgeInsets.only(left: 8),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(
                                    0xFF1E3A8A,
                                  ).withOpacity(0.3),
                                  style: BorderStyle.solid,
                                ),
                              ),
                              child: widget.controller.centerPhoto2 == null
                                  ? Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_a_photo_outlined,
                                          color: const Color(
                                            0xFF1E3A8A,
                                          ).withOpacity(0.7),
                                          size: 42,
                                        ),
                                        const SizedBox(height: 10),
                                        const Text(
                                          "Prendre ou choisir une photo (2)",
                                          style: TextStyle(
                                            color: Color(0xFF1E3A8A),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "Taille maximale conseillée: 10 Mo",
                                          style: TextStyle(
                                            color: Colors.grey.shade500,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    )
                                  : ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Image.file(
                                            widget.controller.centerPhoto2!,
                                            fit: BoxFit.cover,
                                          ),
                                          Container(
                                            color: Colors.black.withOpacity(
                                              0.25,
                                            ),
                                          ),
                                          const Positioned(
                                            top: 8,
                                            right: 8,
                                            child: CircleAvatar(
                                              backgroundColor: Colors.white,
                                              child: Icon(
                                                Icons.edit,
                                                color: Color(0xFF1E3A8A),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),*/
                    //debut------------------
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Text(
                          "E2. Photo du Centre ",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "*",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade700,
                          ),
                        ),
                        const Text(
                          " (Obligatoire)",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Builder(
                      builder: (context) {
                        final photoError = _validatePhotos();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _showImagePickerOptions(0),
                                    child: Container(
                                      height: 180,
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade50,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color:
                                              widget.controller.centerPhoto1 ==
                                                  null
                                              ? Colors.red.withOpacity(0.5)
                                              : const Color(
                                                  0xFF1E3A8A,
                                                ).withOpacity(0.3),
                                          style: BorderStyle.solid,
                                        ),
                                      ),
                                      child:
                                          widget.controller.centerPhoto1 == null
                                          ? Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.add_a_photo_outlined,
                                                  color: Colors.red.withOpacity(
                                                    0.7,
                                                  ),
                                                  size: 42,
                                                ),
                                                const SizedBox(height: 10),
                                                Text(
                                                  "Photo 1 *",
                                                  style: TextStyle(
                                                    color: Colors.red.shade700,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  "Taille maximale conseillée: 10 Mo",
                                                  style: TextStyle(
                                                    color: Colors.grey.shade500,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            )
                                          : ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              child: Stack(
                                                fit: StackFit.expand,
                                                children: [
                                                  Image.file(
                                                    widget
                                                        .controller
                                                        .centerPhoto1!,
                                                    fit: BoxFit.cover,
                                                  ),
                                                  Container(
                                                    color: Colors.black
                                                        .withOpacity(0.25),
                                                  ),
                                                  const Positioned(
                                                    top: 8,
                                                    right: 8,
                                                    child: CircleAvatar(
                                                      backgroundColor:
                                                          Colors.white,
                                                      child: Icon(
                                                        Icons.edit,
                                                        color: Color(
                                                          0xFF1E3A8A,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _showImagePickerOptions(1),
                                    child: Container(
                                      height: 180,
                                      margin: const EdgeInsets.only(left: 8),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade50,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color:
                                              widget.controller.centerPhoto2 ==
                                                  null
                                              ? Colors.red.withOpacity(0.5)
                                              : const Color(
                                                  0xFF1E3A8A,
                                                ).withOpacity(0.3),
                                          style: BorderStyle.solid,
                                        ),
                                      ),
                                      child:
                                          widget.controller.centerPhoto2 == null
                                          ? Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.add_a_photo_outlined,
                                                  color: Colors.red.withOpacity(
                                                    0.7,
                                                  ),
                                                  size: 42,
                                                ),
                                                const SizedBox(height: 10),
                                                Text(
                                                  "Photo 2 *",
                                                  style: TextStyle(
                                                    color: Colors.red.shade700,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  "Taille maximale conseillée: 10 Mo",
                                                  style: TextStyle(
                                                    color: Colors.grey.shade500,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            )
                                          : ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              child: Stack(
                                                fit: StackFit.expand,
                                                children: [
                                                  Image.file(
                                                    widget
                                                        .controller
                                                        .centerPhoto2!,
                                                    fit: BoxFit.cover,
                                                  ),
                                                  Container(
                                                    color: Colors.black
                                                        .withOpacity(0.25),
                                                  ),
                                                  const Positioned(
                                                    top: 8,
                                                    right: 8,
                                                    child: CircleAvatar(
                                                      backgroundColor:
                                                          Colors.white,
                                                      child: Icon(
                                                        Icons.edit,
                                                        color: Color(
                                                          0xFF1E3A8A,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (photoError != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                photoError,
                                style: TextStyle(
                                  color: Colors.red.shade700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    //fin--------------------
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
