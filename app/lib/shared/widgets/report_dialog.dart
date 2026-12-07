import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/listings/data/listings_repository.dart';

Future<void> showReportDialog(
  BuildContext context,
  WidgetRef ref, {
  required String targetType, // 'listing' | 'user'
  required String targetId,
  required String targetLabel,
}) async {
  String selectedReason = 'scam_or_fraud';
  final detailsCtrl = TextEditingController();
  bool submitting = false;

  const reasons = {
    'scam_or_fraud': 'Suspected scam or fraud',
    'prohibited_item': 'Prohibited or unsafe item',
    'spam_or_duplicate': 'Spam or duplicate listing',
    'fake_or_counterfeit': 'Fake or counterfeit item',
    'harassment': 'Harassment or abusive behavior',
    'wrong_category': 'Wrong category or misleading details',
    'other': 'Other reason',
  };

  await showDialog<void>(
    context: context,
    builder:
        (ctx) => StatefulBuilder(
          builder:
              (ctx, setState) => AlertDialog(
                title: Text('Report $targetType'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reporting: $targetLabel',
                        style: Theme.of(ctx).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedReason,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Reason'),
                        items:
                            reasons.entries
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e.key,
                                    child: Text(e.value),
                                  ),
                                )
                                .toList(),
                        onChanged:
                            (v) =>
                                setState(() => selectedReason = v ?? 'other'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: detailsCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Additional details (optional)',
                          hintText:
                              'Share anything that helps our moderation team review this.',
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed:
                        submitting ? null : () => Navigator.of(ctx).pop(),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed:
                        submitting
                            ? null
                            : () async {
                              setState(() => submitting = true);
                              try {
                                await ref
                                    .read(listingsRepositoryProvider)
                                    .submitReport(
                                      targetType: targetType,
                                      targetId: targetId,
                                      reason: selectedReason,
                                      details: detailsCtrl.text,
                                    );
                                if (ctx.mounted) Navigator.of(ctx).pop();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Report submitted. Thank you for keeping Bazaar safe.',
                                      ),
                                    ),
                                  );
                                }
                              } catch (e) {
                                setState(() => submitting = false);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(e.toString())),
                                  );
                                }
                              }
                            },
                    child:
                        submitting
                            ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                            : const Text('Submit report'),
                  ),
                ],
              ),
        ),
  );
  detailsCtrl.dispose();
}
