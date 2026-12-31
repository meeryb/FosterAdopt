import 'package:flutter/material.dart';

class FilterSheet extends StatefulWidget {
  final String category;
  final Map<String, dynamic> currentFilters;

  const FilterSheet({super.key, required this.category, required this.currentFilters});

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late String selectedCity;
  late String selectedAnimal;
  late String selectedGender; // 1. Nouvelle variable pour le genre
  late bool isVaccinated;
  late bool isDeindexed;
  late String sortBy;
  late bool isNeutered;

  @override
  void initState() {
    super.initState();
    selectedCity = widget.currentFilters['city'] ?? 'Toutes';
    selectedAnimal = widget.currentFilters['animalType'] ?? 'Tous';
    selectedGender = widget.currentFilters['gender'] ?? 'Tous'; // 2. Initialisation
    isVaccinated = widget.currentFilters['isVaccinated'] ?? false;
    isDeindexed = widget.currentFilters['isDeindexed'] ?? false;
    sortBy = widget.currentFilters['sortBy'] ?? 'newest';
    isNeutered = widget.currentFilters['isNeutered'] ?? false;
  }

  bool _isDefault() {
    return selectedCity == 'Toutes' &&
        selectedAnimal == 'Tous' &&
        selectedGender == 'Tous' && // 3. Vérification du défaut
        !isVaccinated &&
        !isDeindexed &&
        !isNeutered;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
          child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Filtres", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: _isDefault() ? null : () {
                  // 1. On définit les valeurs par défaut
                  final defaultFilters = {
                    'city': 'Toutes',
                    'animalType': 'Tous',
                    'gender': 'Tous',
                    'isVaccinated': false,
                    'isDeindexed': false,
                    'isNeutered': false,
                    'sortBy': 'newest',
                  };

                  // 2. On ferme le sheet et on renvoie DIRECTEMENT ces valeurs à la HomePage
                  Navigator.pop(context, defaultFilters);
                },
                child: Text(
                  "Réinitialiser",
                  style: TextStyle(
                    color: _isDefault() ? Colors.grey : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Divider(),

          // Filtre par Animal
          const Text("Type d'animal"),
          DropdownButton<String>(
            value: selectedAnimal,
            isExpanded: true,
            items: ['Tous', 'Chat', 'Chien'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => selectedAnimal = v!),
          ),

          const SizedBox(height: 10),

          // 5. NOUVEAU : Filtre par Genre
          const Text("Genre"),
          DropdownButton<String>(
            value: selectedGender,
            isExpanded: true,
            items: [
              const DropdownMenuItem(value: 'Tous', child: Text('Tous')),
              const DropdownMenuItem(value: 'M', child: Text('Mâle')),
              const DropdownMenuItem(value: 'F', child: Text('Femelle')),
            ].toList(),
            onChanged: (v) => setState(() => selectedGender = v!),
          ),

          const SizedBox(height: 10),

          // Filtre par Ville
          const Text("Ville"),
          DropdownButton<String>(
            value: selectedCity,
            isExpanded: true,
            items: ['Toutes', 'Casablanca', 'Rabat', 'Marrakech', 'Tanger', 'Agadir']
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) => setState(() => selectedCity = v!),
          ),

          // Filtres spécifiques à l'Adoption
          if (widget.category == 'adoption') ...[
            const SizedBox(height: 10),
            CheckboxListTile(
              title: const Text("Vacciné uniquement"),
              value: isVaccinated,
              onChanged: (v) => setState(() => isVaccinated = v!),
            ),
            CheckboxListTile(
              title: const Text("Vermifugé uniquement"),
              value: isDeindexed,
              onChanged: (v) => setState(() => isDeindexed = v!),
            ),
            CheckboxListTile(
              title: const Text("Castré / Neutre uniquement"),
              value: isNeutered,
              onChanged: (v) => setState(() => isNeutered = v!),
            ),
          ],

          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent),
              onPressed: () {
                Navigator.pop(context, {
                  'city': selectedCity,
                  'animalType': selectedAnimal,
                  'gender': selectedGender, // 6. Envoi de la valeur
                  'isVaccinated': isVaccinated,
                  'isDeindexed': isDeindexed,
                  'isNeutered': isNeutered,
                  'sortBy': sortBy,
                });
              },
              child: const Text("Appliquer", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      )),
    );
  }
}