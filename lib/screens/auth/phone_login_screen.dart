import 'package:flutter/material.dart';
//import 'auth_api.dart';
import 'otp_screen.dart';
import '../../services/ad_service.dart';

class PhoneLoginScreen extends StatefulWidget {
 // final AuthApi authApi;
 final AdService authApi;

  const PhoneLoginScreen({super.key,
  required this.authApi,});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final TextEditingController phoneController = TextEditingController();
  bool loading = false;
  String? error;

  Future<void> sendOtp() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final phone = phoneController.text.trim();
      await widget.authApi.requestOtp(phone);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtpScreen(
            authApi: widget.authApi,
            phone: phone,
          ),
        ),
      );
    } catch (e) {
      setState(() {
        error = "Erreur lors de l'envoi du code";
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Téléphone',
                hintText: '22236123456',
              ),
            ),
            const SizedBox(height: 16),
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),
            ElevatedButton(
              onPressed: loading ? null : sendOtp,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('Envoyer le code'),
            ),
          ],
        ),
      ),
    );
  }
}