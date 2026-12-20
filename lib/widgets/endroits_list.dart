import 'package:flutter/material.dart';

import '../modele/endroit.dart';
import '../vue/endroit_detail.dart';

class EndroitsList extends StatelessWidget {
  final List<Endroit> endroits;

  const EndroitsList({super.key, required this.endroits});

  @override
  Widget build(BuildContext context) {
    // Vérifier si la liste est vide.
    if (endroits.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off, size: 60, color: Colors.grey.shade400),
            const SizedBox(height: 15),
            const Text(
              'Aucun endroit ajouté pour le moment.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: endroits.length,

      itemBuilder: (context, index) {
        final endroit = endroits[index];

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            // Miniature de la photo.
            leading: CircleAvatar(
              radius: 28,
              backgroundImage: FileImage(endroit.image),
            ),

            title: Text(
              endroit.nom,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),

            subtitle: endroit.adresse != null
                ? Text(endroit.adresse!)
                : const Text('Localisation non renseignée'),

            trailing: const Icon(Icons.arrow_forward_ios, size: 16),

            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => EndroitDetail(endroit: endroit),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
