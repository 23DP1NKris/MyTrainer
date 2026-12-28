// Placeholder start screen until the nutrition and workout sections exist.
import 'package:flutter/material.dart';

import '../common/messages.dart';
import '../demo/db_demo_page.dart';
import '../profile/profile_controller.dart';
import '../profile/profile_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller});
  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.appTitle),
        actions: [
          IconButton(
            tooltip: l.profile,
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ProfilePage(controller: controller))),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final data = controller.data!;
          return RefreshIndicator(
            onRefresh: controller.load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(l.homeGreeting(data.profile.username ?? ''),
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 16),
                Text(l.homeTodayGoals, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                NutritionGoalsCard(goals: data.goals),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.storage_outlined),
                    title: Text(l.dbDemo),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const DbDemoPage())),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
