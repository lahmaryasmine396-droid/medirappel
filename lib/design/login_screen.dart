import 'package:flutter/material.dart';
import 'common.dart';
import 'main_shell.dart';
import 'sign_in_screen.dart';
import 'sign_up_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const LogoBox(size: 90),
              const SizedBox(height: 16),
              const Text('MediRappel',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const Text('Votre santé, notre priorité',
                  style: TextStyle(fontSize: 13, color: Colors.grey)),
              const Spacer(),
              ElevatedButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SignInScreen())),
                child: const Text('Se connecter'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SignUpScreen())),
                child: const Text('Créer un compte'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  userNameNotifier.value = 'Invité';
                  Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const MainShell()),
                      (r) => false);
                },
                child: const Text('Continuer sans compte'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
