import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import '../homescreen.dart';
import '../../theme/transitions.dart';

class RunMyApp extends StatelessWidget {
  const RunMyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Lunch'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            AppRoute.fade(const HomeScreen()),
            (_) => false,
          ),
        ),
      ),
      body: PhotoView(
        imageProvider: const AssetImage("assets/photos/yemekListesi.png"),
        minScale: PhotoViewComputedScale.contained,
        maxScale: PhotoViewComputedScale.covered * 3,
        backgroundDecoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
        ),
      ),
    );
  }
}
