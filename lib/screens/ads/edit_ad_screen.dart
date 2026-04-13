import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/ad_model.dart';
import '../../providers/ad_provider.dart';
import '../../widgets/app_text_field.dart';

class EditAdScreen extends StatefulWidget {
  final AdModel ad;

  const EditAdScreen({super.key, required this.ad});

  @override
  State<EditAdScreen> createState() => _EditAdScreenState();
}

class _EditAdScreenState extends State<EditAdScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late TextEditingController _districtController;
  late TextEditingController _phoneController;
  late TextEditingController _whatsappController;

  int categoryId = 1;
  int cityId = 1;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.ad.title);
    _descriptionController = TextEditingController(text: widget.ad.description);
    _priceController = TextEditingController(text: widget.ad.price?.toString() ?? '');
    _brandController = TextEditingController(text: widget.ad.brand);
    _modelController = TextEditingController(text: widget.ad.model);
    _districtController = TextEditingController(text: widget.ad.district);
    _phoneController = TextEditingController(text: widget.ad.phoneContact);
    _whatsappController = TextEditingController(text: widget.ad.whatsappContact);
  }

  Future<void> _save() async {
    final ok = await context.read<AdProvider>().updateAd(
      adId: widget.ad.id,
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
    );

    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Annonce modifiée')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur de modification')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Modifier annonce')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AppTextField(controller: _titleController, label: 'Titre'),
            const SizedBox(height: 12),
            AppTextField(controller: _descriptionController, label: 'Description', maxLines: 4),
            const SizedBox(height: 12),
            AppTextField(controller: _priceController, label: 'Prix'),
            const SizedBox(height: 12),
            AppTextField(controller: _brandController, label: 'Marque'),
            const SizedBox(height: 12),
            AppTextField(controller: _modelController, label: 'Modèle'),
            const SizedBox(height: 12),
            AppTextField(controller: _districtController, label: 'Quartier'),
            const SizedBox(height: 12),
            AppTextField(controller: _phoneController, label: 'Téléphone'),
            const SizedBox(height: 12),
            AppTextField(controller: _whatsappController, label: 'WhatsApp'),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: provider.loading ? null : _save,
                child: provider.loading
                    ? const CircularProgressIndicator()
                    : const Text('Enregistrer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}