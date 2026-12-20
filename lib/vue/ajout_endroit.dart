import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/endroits_provider.dart';
import '../widgets/image_prise.dart';
import '../widgets/localisation_prise.dart';

class AjoutEndroit extends ConsumerStatefulWidget {
  const AjoutEndroit({super.key});

  @override
  ConsumerState<AjoutEndroit> createState() => _AjoutEndroitState();
}

class _AjoutEndroitState extends ConsumerState<AjoutEndroit> {
  final _nomController = TextEditingController();

  File? _imageSelectionnee;
  double? _latitude;
  double? _longitude;
  String? _adresse;

  void _surPhotoSelectionnee(File image) {
    setState(() {
      _imageSelectionnee = image;
    });
  }

  void _surLocalisationSelectionnee(double lat, double lng, String adresse) {
    setState(() {
      _latitude = lat;
      _longitude = lng;
      _adresse = adresse;
    });
  }

  void _enregistrerEndroit() {
    if (_nomController.text.trim().isEmpty || _imageSelectionnee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir un nom et prendre une photo.'),
        ),
      );

      return;
    }

    ref
        .read(endroitsProvider.notifier)
        .ajouterEndroit(
          nom: _nomController.text.trim(),
          image: _imageSelectionnee!,
          latitude: _latitude,
          longitude: _longitude,
          adresse: _adresse,
        );

    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _nomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajout d’un nouvel endroit')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(
                labelText: 'Nom de l’endroit',
                hintText: 'Exemple : Mon restaurant préféré',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Photographie de l’endroit',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            ImagePrise(onPhotoSelectionnee: _surPhotoSelectionnee),

            const SizedBox(height: 25),

            const Text(
              'Localisation géographique',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            LocalisationPrise(
              onLocalisationSelectionnee: _surLocalisationSelectionnee,
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _enregistrerEndroit,
                icon: const Icon(Icons.save),
                label: const Text('Enregistrer l’endroit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
