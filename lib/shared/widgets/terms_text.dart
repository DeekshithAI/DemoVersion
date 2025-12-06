import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class TermsText extends StatelessWidget {
  const TermsText({
    super.key,
    required this.termsText,
    required this.termsLinkLabel,
    required this.privacyLinkLabel,
    required this.onTapTerms,
    required this.onTapPrivacy,
  });

  final String termsText;
  final String termsLinkLabel;
  final String privacyLinkLabel;
  final VoidCallback onTapTerms;
  final VoidCallback onTapPrivacy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodySmall?.color;
    final linkStyle = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary);

    final parts = termsText.split('Terms of Service');
    final prefix = parts[0];
    final suffixFull = (parts.length > 1) ? parts[1] : '';
    final suffixParts = suffixFull.split('Privacy Policy');
    final middleSuffix = suffixParts[0];
    final end = (suffixParts.length > 1) ? suffixParts[1] : '';

    return Semantics(
      label: termsText,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: prefix, style: theme.textTheme.bodySmall?.copyWith(color: textColor)),
            TextSpan(text: termsLinkLabel, style: linkStyle, recognizer: TapGestureRecognizer()..onTap = onTapTerms),
            TextSpan(text: middleSuffix, style: theme.textTheme.bodySmall?.copyWith(color: textColor)),
            TextSpan(text: privacyLinkLabel, style: linkStyle, recognizer: TapGestureRecognizer()..onTap = onTapPrivacy),
            TextSpan(text: end, style: theme.textTheme.bodySmall?.copyWith(color: textColor)),
          ],
        ),
        textAlign: TextAlign.start,
      ),
    );
  }
}
