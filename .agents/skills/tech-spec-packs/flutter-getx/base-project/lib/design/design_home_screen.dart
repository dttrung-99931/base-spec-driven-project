import 'package:flutter/material.dart';

/// Placeholder home for the design sandbox. Replace or add feature screens here
/// as `/ui-design` produces them (one folder per feature under lib/design/).
class DesignHomeScreen extends StatelessWidget {
  const DesignHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Design workspace')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Draft screens here with /ui-design. One folder per feature under lib/design/<feature>/, '
          'with a design-notes.md.',
        ),
      ),
    );
  }
}
