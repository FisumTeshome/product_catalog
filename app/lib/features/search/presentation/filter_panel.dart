import 'package:flutter/material.dart';

import '../../../shared/models/category_model.dart';
import '../../listings/data/listings_repository.dart';

class FilterPanel extends StatefulWidget {
  final ListingSearchFilter initialFilter;
  final List<CategoryModel> categories;
  final ValueChanged<ListingSearchFilter> onApply;
  final VoidCallback onClear;

  const FilterPanel({
    super.key,
    required this.initialFilter,
    required this.categories,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel> {
  late ListingSearchFilter _draft;
  late TextEditingController _minPriceCtrl;
  late TextEditingController _maxPriceCtrl;
  late TextEditingController _cityCtrl;
  late TextEditingController _sizeCtrl;

  @override
  void initState() {
    super.initState();
    _syncFromWidget(widget.initialFilter);
  }

  @override
  void didUpdateWidget(covariant FilterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilter != widget.initialFilter) {
      _minPriceCtrl.dispose();
      _maxPriceCtrl.dispose();
      _cityCtrl.dispose();
      _sizeCtrl.dispose();
      _syncFromWidget(widget.initialFilter);
    }
  }

  void _syncFromWidget(ListingSearchFilter filter) {
    _draft = filter;
    _minPriceCtrl = TextEditingController(
      text: filter.priceMin != null ? filter.priceMin!.toStringAsFixed(0) : '',
    );
    _maxPriceCtrl = TextEditingController(
      text: filter.priceMax != null ? filter.priceMax!.toStringAsFixed(0) : '',
    );
    _cityCtrl = TextEditingController(text: filter.city ?? '');
    _sizeCtrl = TextEditingController(text: filter.size ?? '');
  }

  @override
  void dispose() {
    _minPriceCtrl.dispose();
    _maxPriceCtrl.dispose();
    _cityCtrl.dispose();
    _sizeCtrl.dispose();
    super.dispose();
  }

  CategoryModel? get _selectedCategory {
    for (final c in widget.categories) {
      if (c.id == _draft.categoryId || c.slug == _draft.categorySlug) return c;
    }
    return null;
  }

  void _submit() {
    final minVal = double.tryParse(_minPriceCtrl.text.trim());
    final maxVal = double.tryParse(_maxPriceCtrl.text.trim());
    widget.onApply(
      _draft.copyWith(
        priceMin: minVal,
        clearPriceMin: minVal == null,
        priceMax: maxVal,
        clearPriceMax: maxVal == null,
        city: _cityCtrl.text.trim(),
        clearCity: _cityCtrl.text.trim().isEmpty,
        size: _sizeCtrl.text.trim(),
        clearSize: _sizeCtrl.text.trim().isEmpty,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedCat = _selectedCategory;

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Filters',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton(
              onPressed: () {
                _minPriceCtrl.clear();
                _maxPriceCtrl.clear();
                _cityCtrl.clear();
                _sizeCtrl.clear();
                setState(() => _draft = const ListingSearchFilter());
                widget.onClear();
              },
              child: const Text('Clear all'),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Category selector
        DropdownButtonFormField<String?>(
          initialValue: selectedCat?.id,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Category'),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('All categories'),
            ),
            ...widget.categories.map(
              (c) =>
                  DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
            ),
          ],
          onChanged: (catId) {
            if (catId == null) {
              setState(() => _draft = _draft.copyWith(clearCategory: true));
            } else {
              final cat = widget.categories.firstWhere((c) => c.id == catId);
              setState(
                () =>
                    _draft = _draft.copyWith(
                      categoryId: cat.id,
                      categorySlug: cat.slug,
                      clearSubcategory: true,
                      attributes: const {},
                    ),
              );
            }
          },
        ),

        // Subcategory selector
        if (selectedCat != null && selectedCat.children.isNotEmpty) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            initialValue:
                selectedCat.children.any((s) => s.id == _draft.subcategoryId)
                    ? _draft.subcategoryId
                    : null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Subcategory'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('All subcategories'),
              ),
              ...selectedCat.children.map(
                (s) =>
                    DropdownMenuItem<String?>(value: s.id, child: Text(s.name)),
              ),
            ],
            onChanged: (subId) {
              setState(
                () =>
                    _draft = _draft.copyWith(
                      subcategoryId: subId,
                      clearSubcategory: subId == null,
                    ),
              );
            },
          ),
        ],

        const SizedBox(height: 16),
        Text('Price range', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _minPriceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Min \$'),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text('–'),
            ),
            Expanded(
              child: TextField(
                controller: _maxPriceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Max \$'),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),
        TextField(
          controller: _cityCtrl,
          decoration: const InputDecoration(
            labelText: 'City',
            hintText: 'e.g. Austin, Seattle, Portland',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
        ),

        const SizedBox(height: 16),
        Text('Condition', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in const [
              ('new', 'New'),
              ('like_new', 'Like New'),
              ('used', 'Used'),
            ])
              FilterChip(
                label: Text(entry.$2),
                selected: _draft.condition == entry.$1,
                onSelected: (selected) {
                  setState(() {
                    _draft = _draft.copyWith(
                      condition: selected ? entry.$1 : null,
                      clearCondition: !selected,
                    );
                  });
                },
              ),
          ],
        ),

        const SizedBox(height: 14),
        TextField(
          controller: _sizeCtrl,
          decoration: const InputDecoration(
            labelText: 'Size / Dimensions',
            hintText: 'e.g. M, L, US 10, Queen',
          ),
        ),

        // Dynamic category attribute filters
        if (selectedCat != null && selectedCat.attributes.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('${selectedCat.name} specs', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          for (final attr in selectedCat.attributes.where(
            (a) => a.isFilterable,
          ))
            if (attr.fieldType == 'select' &&
                (attr.options?.isNotEmpty ?? false))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DropdownButtonFormField<String?>(
                  initialValue: _draft.attributes[attr.key]?.toString(),
                  isExpanded: true,
                  decoration: InputDecoration(labelText: attr.label),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Any ${attr.label}'),
                    ),
                    ...attr.options!.map(
                      (o) => DropdownMenuItem<String?>(
                        value: o.toString(),
                        child: Text(o.toString()),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    final next = Map<String, dynamic>.from(_draft.attributes);
                    if (val == null) {
                      next.remove(attr.key);
                    } else {
                      next[attr.key] = val;
                    }
                    setState(() => _draft = _draft.copyWith(attributes: next));
                  },
                ),
              ),
        ],

        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Negotiable only'),
          value: _draft.negotiable == true,
          onChanged:
              (v) => setState(
                () =>
                    _draft = _draft.copyWith(
                      negotiable: v ? true : null,
                      clearNegotiable: !v,
                    ),
              ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Only with photos'),
          value: _draft.hasPhotos == true,
          onChanged:
              (v) => setState(
                () =>
                    _draft = _draft.copyWith(
                      hasPhotos: v ? true : null,
                      clearHasPhotos: !v,
                    ),
              ),
        ),

        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _submit,
            child: const Text('Apply filters'),
          ),
        ),
      ],
    );
  }
}
