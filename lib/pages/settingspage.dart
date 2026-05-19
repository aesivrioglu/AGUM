import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          // ── Appearance ────────────────────────────────────────────────
          _SectionHeader(label: 'Appearance'),
          const SizedBox(height: 8),
          Card(
            child: Consumer<ThemeProvider>(
              builder: (_, theme, __) => SwitchListTile(
                secondary: Icon(
                  theme.isDarkMode
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  color: scheme.primary,
                ),
                title: const Text('Dark Mode'),
                subtitle: Text(
                  theme.isDarkMode ? 'Dark theme active' : 'Light theme active',
                ),
                value: theme.isDarkMode,
                onChanged: (_) => theme.toggleTheme(),
                activeColor: scheme.primary,
              ),
            ),
          ),

          const SizedBox(height: 28),

          // ── About ─────────────────────────────────────────────────────
          _SectionHeader(label: 'About'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.school_outlined,
                      color: scheme.primary),
                  title: const Text('University'),
                  subtitle: const Text('Ankara Güven Üniversitesi'),
                ),
                Divider(height: 1, indent: 56,
                    color: scheme.outlineVariant),
                ListTile(
                  leading: Icon(Icons.info_outlined,
                      color: scheme.primary),
                  title: const Text('Version'),
                  subtitle: const Text('1.0.0'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
      ),
    );
  }
}
