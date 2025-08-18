import 'package:checklist/services/auth_service.dart';
import 'package:flutter/material.dart';

class SmsCodeScreen extends StatefulWidget {
  final String verificationId;
  const SmsCodeScreen({super.key, required this.verificationId});

  @override
  State<SmsCodeScreen> createState() => _SmsCodeScreenState();
}

class _SmsCodeScreenState extends State<SmsCodeScreen> {
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  Future<void> _submitSmsCode() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    final String result = await _authService.signInWithSmsCode(
      widget.verificationId,
      _codeController.text.trim(),
    );

    if (mounted) {
      if (result == "Sucesso") {
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verificar Código')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.sms, size: 80),
              const SizedBox(height: 24),
              const Text(
                'Digite o código',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Insira o código de 6 dígitos que você recebeu.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _codeController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 6,
                style: const TextStyle(fontSize: 24, letterSpacing: 12),
                // **ALTERAÇÃO AQUI**
                textInputAction: TextInputAction.done, // Mostra o botão "concluir" no teclado
                onFieldSubmitted: (_) => _submitSmsCode(), // Chama a função ao pressionar "concluir"
                decoration: const InputDecoration(
                  labelText: 'Código de 6 dígitos',
                  counterText: '',
                ),
                validator: (value) {
                  if (value == null || value.length < 6) {
                    return 'O código deve ter 6 dígitos.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                ElevatedButton(
                  onPressed: _submitSmsCode,
                  child: const Text('Verificar'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}