import 'package:checklist/services/auth_service.dart';
import 'package:flutter/material.dart';

class EmailPasswordScreen extends StatefulWidget {
  const EmailPasswordScreen({super.key});

  @override
  State<EmailPasswordScreen> createState() => _EmailPasswordScreenState();
}

class _EmailPasswordScreenState extends State<EmailPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  // --- MUDANÇAS AQUI ---
  final _passwordFocusNode = FocusNode(); // 1. Cria um nó de foco para a senha

  bool _isLoading = false;
  bool _isLogin = true;
  String? _errorMessage;

  // 2. Lembra de limpar o FocusNode para evitar vazamento de memória
  @override
  void dispose() {
    _passwordFocusNode.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    String? result;
    if (_isLogin) {
      result = await _authService.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } else {
      result = await _authService.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    }

    if (!mounted) return;

    if (result == "Sucesso") {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      setState(() {
        _errorMessage = result;
        _isLoading = false;
      });
    }
  }

  void _toggleFormType() {
    setState(() {
      _isLogin = !_isLogin;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isLogin ? 'Login com E-mail' : 'Criar Conta')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  _isLogin ? Icons.login : Icons.person_add,
                  size: 80,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 24),
                Text(
                  _isLogin ? 'Bem-vindo de volta!' : 'Crie sua conta',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'E-mail'),
                  // --- MUDANÇAS AQUI ---
                  textInputAction: TextInputAction.next, // 3. Define a ação do 'Enter' como "próximo"
                  onFieldSubmitted: (_) {
                    // 4. Ao submeter, foca no campo da senha
                    FocusScope.of(context).requestFocus(_passwordFocusNode);
                  },
                  validator: (value) =>
                      (value == null || !value.contains('@')) ? 'Insira um e-mail válido' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Senha'),
                  // --- MUDANÇAS AQUI ---
                  focusNode: _passwordFocusNode, // 5. Associa o nó de foco ao campo da senha
                  textInputAction: TextInputAction.done, // 6. Define a ação do 'Enter' como "concluído"
                  onFieldSubmitted: (_) => _submit(), // 7. Ao submeter, chama a função de login/cadastro
                  validator: (value) =>
                      (value == null || value.length < 6) ? 'A senha deve ter pelo menos 6 caracteres' : null,
                ),
                const SizedBox(height: 24),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  ElevatedButton(
                    onPressed: _submit,
                    child: Text(_isLogin ? 'Entrar' : 'Cadastrar'),
                  ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _toggleFormType,
                  child: Text(_isLogin ? 'Não tem uma conta? Cadastre-se' : 'Já tem uma conta? Faça login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}