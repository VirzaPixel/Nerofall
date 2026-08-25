import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart' as ip;

import 'result_screen.dart';

class CameraScreen extends StatefulWidget {
  final ip.ImageSource source;

  const CameraScreen({super.key, required this.source});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  @override
  void initState() {
    super.initState();
    _pickImage();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ip.ImagePicker();
      final ip.XFile? pickedFile = await picker.pickImage(
        source: widget.source,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (pickedFile == null) {
        if (mounted) Navigator.pop(context);
        return;
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(imageFile: File(pickedFile.path)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
