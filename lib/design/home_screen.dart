import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 24),
            decoration: const BoxDecoration(
              color: AppColors.vertFonce,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ValueListenableBuilder<String>(
                            valueListenable: userNameNotifier,
                            builder: (context, n, child) => Text('Bonjour $n 👋',
                                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
                          ),
                          const Text('Prenez soin de vous !',
                              style: TextStyle(color: Colors.white70, fontSize: 13)),
                        ],
                      ),
                    ),
                    const Icon(Icons.notifications_none, color: Colors.white),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(18)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 24,
                            backgroundColor: AppColors.fondClair,
                            child: Icon(Icons.medication, color: AppColors.vertFonce),
                          ),
                          const SizedBox(width: 14),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Prochaine prise', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              Text('08:00', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                              Text('Paracétamol 500 mg', style: TextStyle(fontSize: 13)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: () {}, child: const Text('À prendre')),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Aujourd'hui", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    Text('2 prises restantes', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 12),
                for (final p in demoPrises) PriseTile(p),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
