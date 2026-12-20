import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  void _next(BuildContext context) {
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: AppColors.vertClair.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.notifications_active_rounded,
                    size: 80, color: AppColors.vertFonce),
              ),
              const SizedBox(height: 32),
              const Text('Rappels intelligents',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              const Text(
                'Recevez des notifications à l\'heure pour ne plus jamais oublier vos médicaments.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    Container(
                      margin: const EdgeInsets.all(3),
                      width: i == 0 ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == 0 ? AppColors.vertFonce : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              ElevatedButton(onPressed: () => _next(context), child: const Text('Suivant')),
              TextButton(onPressed: () => _next(context), child: const Text('Passer')),
            ],
          ),
        ),
      ),
    );
  }
}
