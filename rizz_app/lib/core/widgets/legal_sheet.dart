import 'package:flutter/material.dart';

import '../theme/rizz_colors.dart';
import 'rizz_sheet.dart';

/// Plain-language summary sheet used by the Terms and Privacy links.
Future<void> showLegalSheet(
  BuildContext context, {
  required String title,
  required String intro,
  required List<String> points,
}) {
  return showRizzSheet<void>(
    context,
    Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetHeader(title: title, onClose: () => Navigator.of(context).pop()),
          Text(
            intro,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: RizzColors.muted),
          ),
          const SizedBox(height: 16),
          for (final point in points) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 6, right: 10),
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: RizzColors.ink,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text(
                    point,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(height: 1.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: RizzColors.ink,
                backgroundColor: RizzColors.canvas,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Entendido',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
