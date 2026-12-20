import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class DetailScreen extends StatelessWidget {
  final Med med;
  const DetailScreen({super.key, required this.med});

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(med.nom),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [Tab(text: 'Informations'), Tab(text: 'Horaires')],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: TabBarView(
                children: [
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                            color: surface, borderRadius: BorderRadius.circular(16)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Stock disponible',
                                style: TextStyle(fontSize: 12, color: Colors.grey)),
                            const SizedBox(height: 6),
                            Text('${med.stock} comprimés',
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: (med.stock / 20).clamp(0.0, 1.0).toDouble(),
                                minHeight: 8,
                                color: AppColors.vertClair,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                            color: surface, borderRadius: BorderRadius.circular(16)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Remarque',
                                style: TextStyle(fontSize: 12, color: Colors.grey)),
                            const SizedBox(height: 6),
                            Text(med.remarque),
                          ],
                        ),
                      ),
                    ],
                  ),
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text('Horaires de prise',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        children: [
                          for (final h in med.horaires)
                            Chip(
                              avatar: const Icon(Icons.access_time,
                                  size: 16, color: AppColors.vertFonce),
                              label: Text(h),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(onPressed: () {}, child: const Text('Modifier')),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: AppColors.vertFonce),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
