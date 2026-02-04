import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        children: [
          Text(
            'Privacy Policy',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            'Last updated: ${DateTime.now().year}-01-15',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ),
          const SizedBox(height: AppTheme.spacingL),

          _buildSection(
            context,
            'Data Storage',
            'All your journal entries, photos, and settings are stored locally on your device. '
                'We do not collect, transmit, or store any of your personal data on external servers. '
                'Your privacy is completely protected as all data remains on your device.',
          ),

          _buildSection(
            context,
            'Information We Collect',
            'The app stores the following information locally:\n\n'
                '• Journal entries (date, mood, habits, reflections)\n'
                '• Photos you attach to entries\n'
                '• Tags and categories you assign\n'
                '• Your app settings and preferences\n\n'
                'This information is stored in a local database on your device and is never transmitted to any server.',
          ),

          _buildSection(
            context,
            'Data Security',
            'Your data is stored securely on your device using SQLite database. '
                'Photos are saved in your device\'s local storage. '
                'We recommend keeping your device secure with a password or biometric lock to protect your journal entries.',
          ),

          _buildSection(
            context,
            'Data Export and Deletion',
            'You have full control over your data:\n\n'
                '• Export: You can export all your entries to JSON format from the Settings page\n'
                '• Delete: You can delete individual entries or clear all data from the Settings page\n'
                '• Uninstall: Uninstalling the app will remove all local data from your device',
          ),

          _buildSection(
            context,
            'Third-Party Services',
            'This app does not use any third-party analytics, advertising, or tracking services. '
                'No data is shared with third parties.',
          ),

          _buildSection(
            context,
            'Permissions',
            'The app may request the following permissions:\n\n'
                '• Storage: To save and access your journal entries and photos\n'
                '• Camera/Gallery: To attach photos to your journal entries (only when you choose to add photos)\n'
                '• Notifications: To send daily reminders (only if you enable this feature)\n\n'
                'All permissions are used solely for the app\'s functionality and your data remains on your device.',
          ),

          _buildSection(
            context,
            'Children\'s Privacy',
            'This app does not knowingly collect any information from children. '
                'The app is designed for personal journaling and can be used by anyone who can write.',
          ),

          _buildSection(
            context,
            'Changes to This Policy',
            'We may update this privacy policy from time to time. '
                'Any changes will be reflected in the app with an updated "Last updated" date.',
          ),

          _buildSection(
            context,
            'Contact',
            'If you have any questions about this privacy policy, please contact the developer through the app store.',
          ),

          const SizedBox(height: AppTheme.spacingXL),

          Center(
            child: Text(
              '© ${DateTime.now().year} My NoteSelf App',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),

          const SizedBox(height: AppTheme.spacingL),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            content,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}
