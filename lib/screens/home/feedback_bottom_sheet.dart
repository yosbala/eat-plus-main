import 'package:eat_plus/models/order_header.dart';
import 'package:eat_plus/models/user.dart';
import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/l10n/app_localizations.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:flutter/material.dart';

class FeedbackBottomSheet extends StatefulWidget {
  final OrderHeader orderHeader;
  final User user;
  final VoidCallback onFeedbackSubmitted;

  const FeedbackBottomSheet({
    super.key,
    required this.orderHeader,
    required this.user,
    required this.onFeedbackSubmitted,
  });

  @override
  State<FeedbackBottomSheet> createState() => _FeedbackBottomSheetState();
}

class _FeedbackBottomSheetState extends State<FeedbackBottomSheet> {
  int _overallRating = 0;
  String _suggestion = '';
  Map<int, int> _itemRatings = {};
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initializeItemRatings();
  }

  void _initializeItemRatings() {
    if (widget.orderHeader.itemLists != null) {
      for (var item in widget.orderHeader.itemLists!) {
        _itemRatings[item.itemID ?? 0] = 0;
      }
    }
  }

  Future<void> _submitFeedback() async {
    if (_overallRating == 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.pleaseRateOrder)));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final feedbackItems =
          widget.orderHeader.itemLists
              ?.asMap()
              .entries
              .map(
                (entry) => {
                  'ItemID': entry.value.itemID ?? 0,
                  'ItemRating': _itemRatings[entry.value.itemID ?? 0] ?? 0,
                  'Comment': '',
                },
              )
              .toList() ??
          [];

      final apiService = ApiService();
      final success = await apiService.submitFeedback(
        customerID: widget.user.personId ?? 0,
        saleID: widget.orderHeader.id ?? 0,
        rating: _overallRating,
        suggestion: _suggestion,
        feedbackItems: feedbackItems,
      );

      if (!mounted) return;

      // if (success) {
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     SnackBar(
      //       content: Text(context.l10n.feedbackSubmittedSuccess),
      //       backgroundColor: Colors.green,
      //     ),
      //   );
      //   widget.onFeedbackSubmitted();
      // }
      if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.feedbackSubmittedSuccess),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        // Dismiss bottom sheet and trigger refresh
        if (mounted) {
          Navigator.pop(context);
          widget.onFeedbackSubmitted();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.feedbackSubmitFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.connectionErrorMsg),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.shareYourExperience,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.helpUsImproveService,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),

            // Overall Rating
            Text(
              l10n.overallRating,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () => setState(() => _overallRating = index + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons.star,
                        size: 40,
                        color: index < _overallRating
                            ? Colors.amber
                            : Colors.grey[300],
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 24),

            // Items Rating (if available)
            if (widget.orderHeader.itemLists != null &&
                widget.orderHeader.itemLists!.isNotEmpty) ...[
              Text(
                l10n.rateItems,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ...widget.orderHeader.itemLists!.map((item) {
                final itemId = item.itemID ?? 0;
                final currentRating = _itemRatings[itemId] ?? 0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.iName ?? 'Item',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: List.generate(5, (index) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _itemRatings[itemId] = index + 1;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Icon(
                                Icons.star,
                                size: 28,
                                color: index < currentRating
                                    ? Colors.amber
                                    : Colors.grey[300],
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                );
              }).toList(),
              const SizedBox(height: 16),
            ],

            // Suggestion
            Text(
              l10n.suggestion,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              maxLines: 3,
              maxLength: 200,
              onChanged: (value) => _suggestion = value,
              decoration: InputDecoration(
                hintText: l10n.shareYourSuggestion,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitFeedback,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        l10n.submitFeedback,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
