import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () {})],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome 👋',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 10),

            Text('ddd', style: Theme.of(context).textTheme.titleLarge),

            const SizedBox(height: 5),

            Text('email', style: Theme.of(context).textTheme.bodyMedium),

            const SizedBox(height: 30),

            const Divider(),

            const SizedBox(height: 20),

            // Example section
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleMedium,
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    child: const Text('View Products'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    child: const Text('My Orders'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
