import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../models/review.dart';
import '../services/action_service.dart';
import 'common.dart';

class ReviewSection extends StatefulWidget {
  const ReviewSection({super.key, required this.productId});

  final int productId;

  @override
  State<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<ReviewSection> {
  late Future<List<Review>> _reviews = _load();

  Future<List<Review>> _load() async {
    final reviews = await context.read<ActionService>().reviews(
      widget.productId,
    );
    return reviews.reversed.toList(); // yangilari tepada
  }

  void _reload() => setState(() {
    _reviews = _load();
  });

  Future<void> _write() async {
    if (!await requireLogin(context) || !mounted) return;
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ReviewForm(productId: widget.productId),
    );
    if (sent == true && mounted) {
      showMessage(context, 'Sharhingiz qo\'shildi');
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Sharhlar', style: theme.textTheme.titleMedium),
            ),
            TextButton.icon(
              onPressed: _write,
              icon: const Icon(Icons.rate_review_outlined),
              label: const Text('Sharh yozish'),
            ),
          ],
        ),
        FutureBuilder<List<Review>>(
          future: _reviews,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return TextButton(
                onPressed: _reload,
                child: Text('${snapshot.error}\nQayta urinish'),
              );
            }
            final reviews = snapshot.data!;
            if (reviews.isEmpty) return const Text('Hali sharh yo\'q');
            return Column(
              children: [
                for (final review in reviews)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Stars(review.stars.toDouble()),
                    subtitle: review.comment.isEmpty
                        ? null
                        : Text(review.comment),
                    trailing: Text(
                      formatDate(review.createdAt),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ReviewForm extends StatefulWidget {
  const _ReviewForm({required this.productId});

  final int productId;

  @override
  State<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<_ReviewForm> {
  final _comment = TextEditingController();
  int _stars = 5;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<ActionService>().submitReview(
        productId: widget.productId,
        stars: _stars,
        comment: _comment.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      // SnackBar oyna ortida qolib ketadi, shuning uchun shu yerda ko'rsatamiz.
      if (mounted) {
        setState(() {
          _busy = false;
          _error = '$e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    tooltip: '$i yulduz',
                    onPressed: () => setState(() => _stars = i),
                    icon: Icon(
                      i <= _stars ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                  ),
              ],
            ),
            TextField(
              controller: _comment,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Izoh'),
            ),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            SubmitButton(busy: _busy, label: 'Yuborish', onPressed: _send),
          ],
        ),
      ),
    );
  }
}
