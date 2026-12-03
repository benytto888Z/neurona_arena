import 'package:flutter/material.dart';

class CategoriesScreenOLD extends StatelessWidget {
  const CategoriesScreenOLD({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catégories')),
      body: const Center(child: Text('Gestion des catégories - À venir')),
    );
  }
}