import 'package:flutter/material.dart';
import '../../services/auth_api.dart';
import '../../core/storage/token_storage.dart';
import '../../models/otp_verify_request.dart';

class OtpScreen extends StatefulWidget {
  final AuthApi authApi;
  final String phone;
  final Widget redirectAfterLogin;

  const OtpScreen({
    super.key,
    required this.authApi,
    required this.phone,
    required this.redirectAfterLogin,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController codeController = TextEditingController();

  final TokenStorage tokenStorage = TokenStorage();

  bool loading = false;
  String? error;

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  Future<void> verifyOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final response = await widget.authApi.verifyOtp(
        OtpVerifyRequest(
          phone: widget.phone,
          code: codeController.text.trim(),
        ),
      );

      await tokenStorage.saveToken(response.token);

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => widget.redirectAfterLogin,
        ),
        (route) => false,
      );
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  String? validateCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir le code OTP';
    }
    if (value.trim().length < 4) {
      return 'Code invalide';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vérification OTP')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text('Code envoyé au ${widget.phone}'),
              const SizedBox(height: 16),
              TextFormField(
                controller: codeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Code OTP',
                  border: OutlineInputBorder(),
                ),
                validator: validateCode,
              ),
              const SizedBox(height: 16),
              if (error != null)
                Text(
                  error!,
                  style: const TextStyle(color: Colors.red),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : verifyOtp,
                  child: loading
                      ? const CircularProgressIndicator()
                      : const Text('Vérifier'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}