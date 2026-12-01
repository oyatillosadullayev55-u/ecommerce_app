import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api_exception.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _search = TextEditingController();
  List<Category> _categories = [];
  List<Product> _products = [];
  int? _categoryId;
  bool _loading = true;
  String? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final service = context.read<ProductService>();
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final (categories, products) = await (
        _categories.isEmpty ? service.categories() : Future.value(_categories),
        service.products(categoryId: _categoryId),
      ).wait;
      // Foydalanuvchi boshqa kategoriyaga o'tgan bo'lsa, eski javobni tashlaymiz.
      if (!mounted || request != _request) return;
      setState(() {
        _categories = categories;
        _products = products;
        _loading = false;
      });
    } on ParallelWaitError catch (e) {
      final (first, second) = e.errors as (AsyncError?, AsyncError?);
      _fail(request, (first ?? second)!.error);
    } catch (e) {
      _fail(request, e);
    }
  }

  void _fail(int request, Object error) {
    if (!mounted || request != _request) return;
    setState(() {
      _products = [];
      _loading = false;
      _error = error is ApiException ? error.message : '$error';
    });
  }

  void _selectCategory(int? id) {
    if (id == _categoryId) return;
    _categoryId = id;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final visible = query.isEmpty
        ? _products
        : _products
              .where((p) => p.title.toLowerCase().contains(query))
              .toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Mahsulot qidirish',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(_search.clear),
                  ),
            isDense: true,
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(32)),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (_categories.isNotEmpty) _categoryBar(),
          Expanded(child: _body(visible)),
        ],
      ),
    );
  }

  Widget _categoryBar() {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: ChoiceChip(
                label: const Text('Hammasi'),
                selected: _categoryId == null,
                onSelected: (_) => _selectCategory(null),
              ),
            ),
          ),
          for (final c in _categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: ChoiceChip(
                  avatar: c.imageUrl == null
                      ? null
                      : ClipOval(
                          child: ColoredBox(
                            color: Colors.white,
                            child: NetworkPicture(c.imageUrl),
                          ),
                        ),
                  showCheckmark: c.imageUrl == null,
                  label: Text(c.title),
                  selected: _categoryId == c.id,
                  onSelected: (_) => _selectCategory(c.id),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _body(List<Product> products) {
    if (_loading && _products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return MessageView(
        icon: Icons.cloud_off,
        message: _error!,
        onAction: _load,
      );
    }
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: _load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (products.isEmpty)
                const SliverFillRemaining(
                  child: MessageView(
                    icon: Icons.search_off,
                    message: 'Mahsulot topilmadi',
                  ),
                )
              else
                ProductGrid(products),
            ],
          ),
        ),
        if (_loading) const LinearProgressIndicator(),
      ],
    );
  }
}
