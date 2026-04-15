import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/ad_provider.dart';
import '../../widgets/app_text_field.dart';

class CreateAdScreen extends StatefulWidget {
  const CreateAdScreen({super.key});

  @override
  State<CreateAdScreen> createState() => _CreateAdScreenState();
}

class _CreateAdScreenState extends State<CreateAdScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _districtController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  List<File> selectedImages = [];

  int categoryId = 1;
  int cityId = 1;

  Future<void> _pickImages() async {
    final files = await _picker.pickMultiImage(
      imageQuality: 80,
      maxWidth: 1600,
    );
    if (files.isEmpty) return;

    setState(() {
      selectedImages = files.map((e) => File(e.path)).toList();
    });
  }

  Future<void> _submit() async {
    final provider = context.read<AdProvider>();
    final ok = await context.read<AdProvider>().createAd(
      categoryId: categoryId,
      cityId: cityId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      price: num.tryParse(_priceController.text.trim()),
      brand: _brandController.text.trim(),
      model: _modelController.text.trim(),
      district: _districtController.text.trim(),
      phoneContact: _phoneController.text.trim(),
      whatsappContact: _whatsappController.text.trim(),
      images: selectedImages,
    );

    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Annonce créée')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.createAdErrorMessage == null ||
                    provider.createAdErrorMessage!.isEmpty
                ? 'Erreur lors de la création'
                : 'Erreur: ${provider.createAdErrorMessage}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Publier une annonce')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AppTextField(controller: _titleController, label: 'Titre'),
            const SizedBox(height: 12),
            AppTextField(controller: _descriptionController, label: 'Description', maxLines: 4),
            const SizedBox(height: 12),
            AppTextField(controller: _priceController, label: 'Prix', keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            AppTextField(controller: _brandController, label: 'Marque'),
            const SizedBox(height: 12),
            AppTextField(controller: _modelController, label: 'Modèle'),
            const SizedBox(height: 12),
            AppTextField(controller: _districtController, label: 'Quartier'),
            const SizedBox(height: 12),
            AppTextField(controller: _phoneController, label: 'Téléphone', keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
            AppTextField(controller: _whatsappController, label: 'WhatsApp', keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: categoryId,
              items: const [
                DropdownMenuItem(value: 1, child: Text('Voitures')),
                DropdownMenuItem(value: 2, child: Text('Immobilier')),
                DropdownMenuItem(value: 3, child: Text('Téléphones')),
              ],
              onChanged: (v) => setState(() => categoryId = v ?? 1),
              decoration: const InputDecoration(labelText: 'Catégorie'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: cityId,
              items: const [
                DropdownMenuItem(value: 1, child: Text('Nouakchott')),
                DropdownMenuItem(value: 2, child: Text('Nouadhibou')),
              ],
              onChanged: (v) => setState(() => cityId = v ?? 1),
              decoration: const InputDecoration(labelText: 'Ville'),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                onPressed: _pickImages,
                icon: const Icon(Icons.photo_library),
                label: const Text('Choisir des images'),
              ),
            ),
            const SizedBox(height: 12),
            if (selectedImages.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: selectedImages.map((file) {
                  return Image.file(file, width: 90, height: 90, fit: BoxFit.cover);
                }).toList(),
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: provider.loading ? null : _submit,
                child: provider.loading
                    ? const CircularProgressIndicator()
                    : const Text('Publier'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
