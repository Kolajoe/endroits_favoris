import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';

class LocalisationPrise extends StatefulWidget {
  final void Function(double lat, double lng, String adresse)
  onLocalisationSelectionnee;

  const LocalisationPrise({
    super.key,
    required this.onLocalisationSelectionnee,
  });

  @override
  State<LocalisationPrise> createState() => _LocalisationPriseState();
}

class _LocalisationPriseState extends State<LocalisationPrise> {
  double? _latitude;
  double? _longitude;
  String? _adresse;
  bool _chargement = false;

  Future<void> _obtenirLocalisation() async {
    setState(() {
      _chargement = true;
    });

    try {
      bool serviceActive = await Geolocator.isLocationServiceEnabled();

      if (!serviceActive) {
        throw Exception('Active le service de localisation.');
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Permission de localisation refusée.');
      }

      Position position = await Geolocator.getCurrentPosition();

      final latitude = position.latitude;
      final longitude = position.longitude;

      String adresse = 'Latitude : $latitude, Longitude : $longitude';

      try {
        final geocoding = Geocoding();

        final placemarks = await geocoding.placemarkFromCoordinates(
          latitude,
          longitude,
        );

        if (placemarks.isNotEmpty) {
          final lieu = placemarks.first;

          adresse = [lieu.name, lieu.locality, lieu.country]
              .where((element) => element != null && element.isNotEmpty)
              .join(', ');
        }
      } catch (e) {
        debugPrint('Géocodage indisponible : $e');
      }

      if (!mounted) return;

      setState(() {
        _latitude = latitude;
        _longitude = longitude;
        _adresse = adresse;
      });

      widget.onLocalisationSelectionnee(latitude, longitude, adresse);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Erreur : $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _chargement = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_chargement) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_latitude != null && _longitude != null) {
      final position = LatLng(_latitude!, _longitude!);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 220,
            child: FlutterMap(
              options: MapOptions(initialCenter: position, initialZoom: 15),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.endroits_favoris',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: position,
                      width: 45,
                      height: 45,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _adresse ?? '',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      );
    }

    return Center(
      child: ElevatedButton.icon(
        onPressed: _obtenirLocalisation,
        icon: const Icon(Icons.location_on),
        label: const Text('Obtenir ma localisation'),
      ),
    );
  }
}
