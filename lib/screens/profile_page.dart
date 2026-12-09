import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../models/auth_user.dart';
import '../providers/profile_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/profile_image.dart';
import '../location/map_picker_page.dart';

class ProfilePage extends ConsumerStatefulWidget {
  final AuthUser user;

  const ProfilePage({
    super.key,
    required this.user,
  });

  @override
  ConsumerState<ProfilePage> createState() =>
      _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController currentPasswordController;
  late TextEditingController newPasswordController;
  late TextEditingController confirmPasswordController;

  final ImagePicker picker = ImagePicker();

  File? selectedImage;

  String? selectedAddress;
  double? selectedLatitude;
  double? selectedLongitude;

  bool showPasswords = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.user.name,
    );

    emailController = TextEditingController(
      text: widget.user.email,
    );

    currentPasswordController = TextEditingController();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();

    selectedAddress = widget.user.address;
    selectedLatitude = widget.user.latitude;
    selectedLongitude = widget.user.longitude;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  // Sélectionner une photo depuis la galerie.
  Future<void> pickProfileImage() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
      );

      if (image == null || !mounted) return;

      setState(() {
        selectedImage = File(image.path);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  // Ouvrir la carte et récupérer la localisation.
  Future<void> selectLocation() async {
    final user = ref.read(authProvider);

    if (user == null) return;

    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => MapPickerPage(
          initialLatitude:
          selectedLatitude ?? user.latitude,
          initialLongitude:
          selectedLongitude ?? user.longitude,
          initialAddress:
          selectedAddress ?? user.address,
        ),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      selectedAddress = result['address']?.toString();

      final latitude = result['latitude'];
      final longitude = result['longitude'];

      selectedLatitude =
      latitude is num ? latitude.toDouble() : null;

      selectedLongitude =
      longitude is num ? longitude.toDouble() : null;
    });
  }

  // Enregistrer toutes les modifications.
  Future<void> saveProfile() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();

    final currentPassword =
        currentPasswordController.text;

    final newPassword =
    newPasswordController.text.trim();

    final confirmPassword =
    confirmPasswordController.text.trim();

    // Vérifier le nom et l'adresse e-mail.
    if (name.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez remplir le nom et l’adresse e-mail',
          ),
        ),
      );
      return;
    }

    // Vérifier le format de l'e-mail.
    if (!RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adresse e-mail invalide'),
        ),
      );
      return;
    }

    // Vérifier le mot de passe actuel.
    if (newPassword.isNotEmpty &&
        currentPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Entrez votre mot de passe actuel',
          ),
        ),
      );
      return;
    }

    // Vérifier la confirmation uniquement
    // lorsqu'un nouveau mot de passe est saisi.
    if (newPassword.isNotEmpty &&
        newPassword != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Les mots de passe ne correspondent pas',
          ),
        ),
      );
      return;
    }

    // Empêcher une confirmation seule.
    if (newPassword.isEmpty &&
        confirmPassword.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez saisir le nouveau mot de passe',
          ),
        ),
      );
      return;
    }

    try {
      var user = ref.read(authProvider);

      if (user == null) {
        throw Exception('Utilisateur non connecté');
      }

      // 1. Enregistrer les informations du profil.
      await ref.read(profileProvider.notifier).updateProfile(
        user: user,
        name: name,
        email: email,
        currentPassword: newPassword.isNotEmpty
            ? currentPassword
            : null,
        newPassword:
        newPassword.isNotEmpty ? newPassword : null,
        address: selectedAddress,
        latitude: selectedLatitude,
        longitude: selectedLongitude,
      );

      // Récupérer l'utilisateur actualisé par Riverpod.
      user = ref.read(authProvider) ?? user;

      // 2. Envoyer la photo si une nouvelle photo a été choisie.
      if (selectedImage != null) {
        await ref.read(profileProvider.notifier)
            .uploadProfileImage(
          user: user,
          image: selectedImage!,
        );
      }

      if (!mounted) return;

      setState(() {
        selectedImage = null;
        currentPasswordController.clear();
        newPasswordController.clear();
        confirmPasswordController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profil et photo enregistrés avec succès',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final isLoading = ref.watch(profileProvider);

    final currentUser = user ?? widget.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // Photo de profil et bouton caméra.
            GestureDetector(
              onTap: isLoading ? null : pickProfileImage,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  selectedImage != null
                      ? CircleAvatar(
                    radius: 55,
                    backgroundImage:
                    FileImage(selectedImage!),
                  )
                      : ProfileImage(
                    imageUrl: currentUser.profileImage,
                    radius: 55,
                  ),

                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.green,
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Text(
              currentUser.role.toUpperCase(),
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            // Informations personnelles.
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Personal information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nom complet',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Adresse e-mail',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            // Modification du mot de passe.
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Change password',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: currentPasswordController,
              obscureText: !showPasswords,
              decoration: const InputDecoration(
                labelText: 'Mot de passe actuel',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: newPasswordController,
              obscureText: !showPasswords,
              decoration: const InputDecoration(
                labelText: 'Nouveau mot de passe',
                prefixIcon: Icon(Icons.lock_outline),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: confirmPasswordController,
              obscureText: !showPasswords,
              decoration: const InputDecoration(
                labelText: 'Confirmer le mot de passe',
                prefixIcon: Icon(Icons.lock_outline),
                border: OutlineInputBorder(),
              ),
            ),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Afficher les mots de passe',
              ),
              value: showPasswords,
              onChanged: (value) {
                setState(() {
                  showPasswords = value ?? false;
                });
              },
            ),

            const SizedBox(height: 25),

            // Localisation.
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Location',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.grey.shade400,
                ),
                borderRadius: BorderRadius.circular(10),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.green,
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: Text(
                          selectedAddress ??
                              'Aucune adresse sélectionnée',
                        ),
                      ),
                    ],
                  ),

                  if (selectedLatitude != null &&
                      selectedLongitude != null) ...[
                    const SizedBox(height: 8),

                    Text(
                      'Latitude : $selectedLatitude',
                    ),

                    Text(
                      'Longitude : $selectedLongitude',
                    ),
                  ],

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed:
                      isLoading ? null : selectLocation,
                      icon: const Icon(Icons.map),
                      label: const Text(
                        'Choisir sur la carte',
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Enregistrer les modifications.
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed:
                isLoading ? null : saveProfile,

                icon: isLoading
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.save),

                label: Text(
                  isLoading
                      ? 'Enregistrement...'
                      : 'Enregistrer les modifications',
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}