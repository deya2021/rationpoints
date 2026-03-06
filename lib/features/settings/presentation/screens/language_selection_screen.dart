import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Language selection screen
class LanguageSelectionScreen extends ConsumerWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: Implement language selection in Phase 4
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Language'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.language, size: 64),
            SizedBox(height: 16),
            Text('Language Selection Screen'),
            SizedBox(height: 8),
            Text(
              'Arabic / French / English selection will be implemented in Phase 4',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
