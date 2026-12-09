
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class ProfileImage extends StatefulWidget {
  final String? imageUrl;
  final double radius;

  const ProfileImage({
    super.key,
    this.imageUrl,
    this.radius = 50,
  });

  @override
  State<ProfileImage> createState() => _ProfileImageState();
}

class _ProfileImageState extends State<ProfileImage> {
  late Future<Uint8List?> _imageFuture;

  String? _getImagePath() {
    String? path = widget.imageUrl?.trim();

    if (path == null || path.isEmpty) {
      return null;
    }

    // Si le chemin est relatif, construire l'URL complète.
    if (!path.startsWith('http://') &&
        !path.startsWith('https://')) {
      path = '${AuthService.baseUrl}'
          '${path.replaceFirst(RegExp(r'^/+'), '')}';
    }

    return path;
  }

  Future<Uint8List?> _loadImage() async {
    try {
      final imagePath = _getImagePath();

      if (imagePath == null) {
        return null;
      }

      // Utiliser le client HTTPS qui connaît notre certificat CA.
      final client = await AuthService.secureClient;

      final response = await client.get(
        Uri.parse(imagePath),
      );

      if (response.statusCode == 200 &&
          response.bodyBytes.isNotEmpty) {
        return response.bodyBytes;
      }

      debugPrint(
        'Erreur chargement image : ${response.statusCode}',
      );

      return null;
    } catch (e) {
      debugPrint('Erreur image profil : $e');
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _imageFuture = _loadImage();
  }

  @override
  void didUpdateWidget(covariant ProfileImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.imageUrl != widget.imageUrl) {
      _imageFuture = _loadImage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: widget.radius,
      backgroundColor: Colors.green.shade100,
      child: ClipOval(
        child: SizedBox(
          width: widget.radius * 2,
          height: widget.radius * 2,
          child: FutureBuilder<Uint8List?>(
            future: _imageFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                );
              }

              if (snapshot.hasData && snapshot.data != null) {
                return Image.memory(
                  snapshot.data!,
                  width: widget.radius * 2,
                  height: widget.radius * 2,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _defaultIcon();
                  },
                );
              }

              return _defaultIcon();
            },
          ),
        ),
      ),
    );
  }

  Widget _defaultIcon() {
    return Icon(
      Icons.person,
      size: widget.radius,
      color: Colors.green,
    );
  }
}