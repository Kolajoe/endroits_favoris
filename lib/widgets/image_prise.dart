import 'dart:io';

import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';

class ImagePrise extends StatefulWidget {
  final void Function(File image) onPhotoSelectionnee;

  const ImagePrise({super.key, required this.onPhotoSelectionnee});

  @override
  State<ImagePrise> createState() => _ImagePriseState();
}

class _ImagePriseState extends State<ImagePrise> {
  File? _photoSelectionnee;

  Future<void> _prendrePhoto() async {
    final imagePicker = ImagePicker();

    final image = await imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: 600,
    );

    if (image == null) {
      return;
    }

    final imageFile = File(image.path);

    setState(() {
      _photoSelectionnee = imageFile;
    });

    widget.onPhotoSelectionnee(imageFile);
  }

  @override
  Widget build(BuildContext context) {
    if (_photoSelectionnee == null) {
      return Center(
        child: TextButton.icon(
          onPressed: _prendrePhoto,
          icon: const Icon(Icons.camera_alt),
          label: const Text('Prendre une photo'),
        ),
      );
    }

    return GestureDetector(
      onTap: _prendrePhoto,
      child: Image.file(
        _photoSelectionnee!,
        height: 250,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }
}
