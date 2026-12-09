import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class MapPickerPage extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final String? initialAddress;

  const MapPickerPage({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.initialAddress,
  });

  @override
  State<MapPickerPage> createState() => _MapPickerPageState();
}

class _MapPickerPageState extends State<MapPickerPage> {
  final MapController _mapController = MapController();

  // Geocoding 5.0.1 : langue française
  final Geocoding _geocoding = Geocoding(
    locale: const Locale('fr'),
  );

  static const LatLng _defaultLocation =
  LatLng(36.2633, 6.6931);

  late LatLng _selectedLocation;

  String _selectedAddress = '';

  bool _isLoading = false;
  bool _isSearchingAddress = false;

  // Identifiant de la dernière recherche
  int _addressRequestId = 0;

  @override
  void initState() {
    super.initState();

    if (widget.initialLatitude != null &&
        widget.initialLongitude != null) {
      _selectedLocation = LatLng(
        widget.initialLatitude!,
        widget.initialLongitude!,
      );
    } else {
      _selectedLocation = _defaultLocation;
    }

    _selectedAddress = widget.initialAddress ?? '';
  }

  // =========================
  // SELECT LOCATION
  // =========================

  Future<void> _selectLocation(LatLng position) async {
    setState(() {
      _selectedLocation = position;
      _selectedAddress = 'Recherche de l’adresse...';
      _isSearchingAddress = true;
    });

    await _getAddressFromCoordinates(position);
  }

  // =========================
  // GET ADDRESS
  // =========================

  Future<void> _getAddressFromCoordinates(
      LatLng position,
      ) async {
    final requestId = ++_addressRequestId;

    try {
      final placemarks =
      await _geocoding.placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (!mounted || requestId != _addressRequestId) {
        return;
      }

      if (placemarks.isEmpty) {
        setState(() {
          _selectedAddress = 'Adresse non disponible';
        });
        return;
      }

      final place = placemarks.first;

      final address = [
        place.street,
        place.subLocality,
        place.locality,
        place.administrativeArea,
        place.country,
      ]
          .where(
            (value) =>
        value != null && value.trim().isNotEmpty,
      )
          .join(', ');

      setState(() {
        _selectedAddress = address.isEmpty
            ? 'Adresse non disponible'
            : address;
      });
    } catch (e) {
      if (!mounted || requestId != _addressRequestId) {
        return;
      }

      setState(() {
        _selectedAddress =
        'Impossible de récupérer l’adresse';
      });

      debugPrint('Geocoding error: $e');
    } finally {
      if (mounted && requestId == _addressRequestId) {
        setState(() {
          _isSearchingAddress = false;
        });
      }
    }
  }

  // =========================
  // CURRENT LOCATION
  // =========================

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Vérifier si le GPS est activé
      final serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showMessage('Veuillez activer la localisation.');
        return;
      }

      // Vérifier les permissions
      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showMessage(
          'Permission de localisation refusée.',
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage(
          'Permission refusée définitivement. '
              'Autorisez la localisation dans les paramètres.',
        );
        return;
      }

      // Récupérer la position actuelle
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final currentLocation = LatLng(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        _selectedLocation = currentLocation;
        _selectedAddress = 'Recherche de l’adresse...';
        _isSearchingAddress = true;
      });

      // Déplacer la carte
      _mapController.move(currentLocation, 16);

      // Récupérer l'adresse
      await _getAddressFromCoordinates(currentLocation);
    } catch (e) {
      _showMessage('Erreur de localisation : $e');
      debugPrint('Location error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // =========================
  // SHOW MESSAGE
  // =========================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // =========================
  // CONFIRM LOCATION
  // =========================

  void _confirmLocation() {
    if (_isSearchingAddress ||
        _selectedAddress.isEmpty ||
        _selectedAddress == 'Recherche de l’adresse...') {
      _showMessage(
        'Veuillez attendre la récupération de l’adresse.',
      );
      return;
    }

    if (_selectedAddress.startsWith('Impossible') ||
        _selectedAddress == 'Adresse non disponible') {
      _showMessage(
        'Adresse indisponible. Réessayez.',
      );
      return;
    }

    Navigator.pop(context, {
      'latitude': _selectedLocation.latitude,
      'longitude': _selectedLocation.longitude,
      'address': _selectedAddress,
    });
  }

  // =========================
  // BUILD
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choisir une adresse'),
        centerTitle: true,
      ),

      body: Column(
        children: [
          // MAP
          Expanded(
            child: FlutterMap(
              mapController: _mapController,

              options: MapOptions(
                initialCenter: _selectedLocation,
                initialZoom: 15,

                onTap: (tapPosition, point) {
                  _selectLocation(point);
                },
              ),

              children: [
                // OpenStreetMap
                TileLayer(
                  urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName:
                  'com.example.pharmacy_app',
                ),

                // SELECTED LOCATION MARKER
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _selectedLocation,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 45,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ADDRESS INFORMATION
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 5,
                  offset: const Offset(0, -2),
                ),
              ],
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Adresse sélectionnée',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  _selectedAddress.isEmpty
                      ? 'Appuyez sur la carte pour choisir une adresse.'
                      : _selectedAddress,
                ),

                const SizedBox(height: 8),

                Text(
                  'Latitude : ${_selectedLocation.latitude}\n'
                      'Longitude : ${_selectedLocation.longitude}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 15),

                // CURRENT LOCATION BUTTON
                SizedBox(
                  width: double.infinity,

                  child: OutlinedButton.icon(
                    onPressed:
                    _isLoading ? null : _getCurrentLocation,

                    icon: _isLoading
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                        : const Icon(Icons.my_location),

                    label: const Text(
                      'Utiliser ma position actuelle',
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // CONFIRM BUTTON
                SizedBox(
                  width: double.infinity,

                  child: ElevatedButton.icon(
                    onPressed: _confirmLocation,

                    icon: const Icon(Icons.check),

                    label: const Text(
                      'Confirmer cette adresse',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
