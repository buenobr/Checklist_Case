import 'package:checklist/screens/sms_code_screen.dart';
import 'package:checklist/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PhoneAuthScreen extends StatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  void _sendSmsCode() {
    // Evita múltiplos cliques
    if (_isLoading || !_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    String phoneNumber = _phoneController.text.trim();
    if (!phoneNumber.startsWith('+')) {
      phoneNumber = '+55$phoneNumber';
    }

    _authService.verifyPhoneNumber(
      context: context,
      phoneNumber: phoneNumber,
      onCodeSent: (verificationId, resendToken) {
        if (mounted) {
          setState(() => _isLoading = false);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SmsCodeScreen(verificationId: verificationId),
            ),
          );
        }
      },
      onVerificationFailed: (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro ao verificar número: ${e.message}')),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login com Telefone')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.phone_android, size: 80),
              const SizedBox(height: 24),
              const Text(
                'Digite seu telefone',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Vamos enviar um código de verificação via SMS.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                // **ALTERAÇÃO AQUI**
                textInputAction: TextInputAction.done, // Mostra o botão "concluir" no teclado
                onFieldSubmitted: (_) => _sendSmsCode(), // Chama a função ao pressionar "concluir"
                decoration: const InputDecoration(
                  labelText: 'Telefone com DDD',
                  prefixText: '+55 ',
                ),
                validator: (value) {
                  if (value == null || value.length < 10) {
                    return 'Por favor, insira um número válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                ElevatedButton(
                  onPressed: _sendSmsCode,
                  child: const Text('Receber Código'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}