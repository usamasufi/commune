import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/utils/context_extensions.dart';
import 'package:commune/utils/phone_utils.dart';
import 'package:commune/utils/utils.dart';
import 'package:commune/widgets/contact_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactDetailsView extends StatelessWidget {
  const ContactDetailsView({
    super.key,
    required this.name,
    required this.number,
  });

  final String name;
  final String number;

  String get _normalized => PhoneUtils.normalize(number);

  /// "+92 302 0888268", or whatever was passed if it isn't a valid number.
  String get _displayNumber =>
      _normalized.isEmpty ? number : PhoneUtils.display(_normalized);

  /// Digits for the dialer and the clipboard: "+923020888268".
  String get _dialNumber => _normalized.isEmpty ? number : '+$_normalized';

  Future<void> _copyNumber(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _dialNumber));
    if (context.mounted) context.showSnackBar('Number copied');
  }

  Future<void> _call(BuildContext context) async {
    final opened = await launchUrl(Uri(scheme: 'tel', path: _dialNumber));
    if (!opened && context.mounted) {
      context.showSnackBar('Could not open the dialer');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Contact info')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          children: [
            Center(
              child: ContactAvatar(name: name, seed: _normalized, radius: 56),
            ),
            AppSpacing.lg.vGap,
            Text(
              name,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall,
            ),
            AppSpacing.xs.vGap,
            Text(
              _displayNumber,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: context.colors.textMuted,
              ),
            ),
            AppSpacing.xl.vGap,
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ActionButton(
                  icon: Icons.chat_bubble_outline,
                  label: 'Message',
                  // We came from this chat, so going back is "message".
                  onTap: () => Navigator.pop(context),
                ),
                AppSpacing.xxl.hGap,
                _ActionButton(
                  icon: Icons.call_outlined,
                  label: 'Call',
                  onTap: () => _call(context),
                ),
              ],
            ),
            AppSpacing.xl.vGap,
            const Divider(height: 0),
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: Text(_displayNumber),
              subtitle: const Text('Phone'),
              trailing: IconButton(
                icon: const Icon(Icons.copy_outlined),
                onPressed: () => _copyNumber(context),
              ),
              onLongPress: () => _copyNumber(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: context.colors.accentSoft,
              child: Icon(icon, color: context.colors.accent),
            ),
            AppSpacing.xs.vGap,
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
