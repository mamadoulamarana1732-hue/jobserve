import 'package:material_ui/material_ui.dart';

import '../models/user.dart';
import '../services/api_service.dart';
import '../style_constants.dart';
import '../widgets/auth_field.dart';
import 'login.dart';

class RegisterPage extends StatefulWidget {
  final VoidCallback onAuthenticated;

  const RegisterPage({super.key, required this.onAuthenticated});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final api = ApiService();

  final firstnameController = TextEditingController();
  final lastnameController = TextEditingController();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool submitted = false;
  bool loading = false;
  String? error;

  @override
  void dispose() {
    firstnameController.dispose();
    lastnameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void refresh(String value) {
    setState(() {});
  }

  void openLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LoginPage(
          onAuthenticated: widget.onAuthenticated,
        ),
      ),
    );
  }

  Future<void> submit() async {
    setState(() {
      submitted = true;
      error = null;
    });

    if (requiredError(submitted, firstnameController) != null ||
        requiredError(submitted, lastnameController) != null ||
        requiredError(submitted, usernameController) != null ||
        emailError(submitted, emailController) != null ||
        requiredError(submitted, passwordController) != null) {
      return;
    }

    setState(() => loading = true);

    try {
      final user = User(
        firstname: firstnameController.text.trim(),
        lastname: lastnameController.text.trim(),
        username: usernameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      // Enregistrement dans la base de données
      await api.createUser(user);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Inscription réussie !'),
        ),
      );

      // Redirection uniquement après succès
      openLogin();

    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
      });

      print('Erreur inscription : $e');

    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(margin),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Inscription',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),

                SizedBox(height: margin),

                AuthField(
                  label: 'Prénom',
                  controller: firstnameController,
                  errorText: requiredError(
                    submitted,
                    firstnameController,
                  ),
                  onChanged: refresh,
                ),

                const SizedBox(height: 16),

                AuthField(
                  label: 'Nom',
                  controller: lastnameController,
                  errorText: requiredError(
                    submitted,
                    lastnameController,
                  ),
                  onChanged: refresh,
                ),

                const SizedBox(height: 16),

                AuthField(
                  label: "Nom d'utilisateur",
                  controller: usernameController,
                  errorText: requiredError(
                    submitted,
                    usernameController,
                  ),
                  onChanged: refresh,
                ),

                const SizedBox(height: 16),

                AuthField(
                  label: 'E-mail',
                  controller: emailController,
                  errorText: emailError(
                    submitted,
                    emailController,
                  ),
                  onChanged: refresh,
                  keyboardType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 16),

                AuthField(
                  label: 'Mot de passe',
                  controller: passwordController,
                  errorText: requiredError(
                    submitted,
                    passwordController,
                  ),
                  onChanged: refresh,
                  obscureText: true,
                ),

                SizedBox(height: margin),

                if (error != null) ...[
                  Text(
                    error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 12),
                ],

                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                  ),
                  onPressed: loading ? null : submit,
                  child: loading
                      ? const CircularProgressIndicator()
                      : const Text("S'inscrire"),
                ),

                const SizedBox(height: 8),

                TextButton(
                  onPressed: loading ? null : openLogin,
                  child: Text(
                    'Déjà un compte ? Se connecter',
                    style: TextStyle(color: blue),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}