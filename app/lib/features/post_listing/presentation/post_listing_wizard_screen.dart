import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/config/feature_flags.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/category_model.dart';
import '../../../shared/widgets/formatters.dart';
import '../../listings/providers/listings_provider.dart';
import '../providers/post_wizard_provider.dart';

class PostListingWizardScreen extends ConsumerStatefulWidget {
  final String? editListingId;
  const PostListingWizardScreen({super.key, this.editListingId});

  @override
  ConsumerState<PostListingWizardScreen> createState() =>
      _PostListingWizardScreenState();
}

class _PostListingWizardScreenState
    extends ConsumerState<PostListingWizardScreen> {
  final _picker = ImagePicker();

  static const _stepTitles = [
    '1. Photos',
    '2. Category & Details',
    '3. Price & Condition',
    '4. Location & Contact',
    '5. Review & Publish',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(postWizardProvider.notifier).reset();
      ref
          .read(postWizardProvider.notifier)
          .restoreDraftOrEdit(widget.editListingId);
    });
  }

  Future<void> _pickImages(ImageSource source) async {
    try {
      if (source == ImageSource.gallery) {
        final picked = await _picker.pickMultiImage(imageQuality: 85, limit: 8);
        for (final file in picked) {
          final bytes = await file.readAsBytes();
          await ref
              .read(postWizardProvider.notifier)
              .addAndUploadPhoto(bytes: bytes, filename: file.name);
        }
      } else {
        final file = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );
        if (file != null) {
          final bytes = await file.readAsBytes();
          await ref
              .read(postWizardProvider.notifier)
              .addAndUploadPhoto(bytes: bytes, filename: file.name);
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not access image picker: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wiz = ref.watch(postWizardProvider);
    final categories = ref.watch(categoriesProvider).valueOrNull ?? [];
    final flags =
        ref.watch(featureFlagsProvider).valueOrNull ?? const FeatureFlags();
    final theme = Theme.of(context);

    // Clear success state after publishing
    if (wiz.publishedListing != null) {
      final listing = wiz.publishedListing!;
      return Scaffold(
        appBar: AppBar(title: const Text('Listing published')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppTheme.successGreen.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 40,
                          color: AppTheme.successGreen,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        listing.status == 'draft'
                            ? 'Saved to drafts!'
                            : 'Your listing is live!',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        listing.title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {
                            ref.invalidate(homeFeedProvider);
                            context.go('/listing/${listing.id}');
                          },
                          child: const Text('View listing'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            ref.read(postWizardProvider.notifier).reset();
                          },
                          child: const Text('Post another item'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    CategoryModel? selectedCategory;
    for (final c in categories) {
      if (c.id == wiz.categoryId) selectedCategory = c;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          wiz.editingListingId != null ? 'Edit listing' : 'Post a listing',
        ),
        actions: [
          TextButton(
            onPressed:
                wiz.isSubmitting
                    ? null
                    : () async {
                      final saved = await ref
                          .read(postWizardProvider.notifier)
                          .submit(status: 'draft');
                      if (saved != null) {
                        ref.invalidate(myListingsProvider('draft'));
                      }
                    },
            child: const Text('Save draft'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar + Step Header
          LinearProgressIndicator(
            value: (wiz.step + 1) / _stepTitles.length,
            minHeight: 4,
            backgroundColor: theme.colorScheme.surfaceContainer,
            color: AppTheme.sellOrange,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _stepTitles[wiz.step],
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Step ${wiz.step + 1} of ${_stepTitles.length}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (wiz.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Material(
                  color: theme.colorScheme.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            wiz.error!,
                            style: TextStyle(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: switch (wiz.step) {
                    0 => _buildPhotosStep(wiz, theme),
                    1 => _buildCategoryDetailsStep(
                      wiz,
                      categories,
                      selectedCategory,
                      theme,
                    ),
                    2 => _buildPriceConditionStep(
                      wiz,
                      flags.supportedCurrencies,
                      theme,
                    ),
                    3 => _buildLocationContactStep(wiz, theme),
                    _ => _buildReviewStep(wiz, selectedCategory, theme),
                  },
                ),
              ),
            ),
          ),

          // Bottom navigation controls
          SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(top: BorderSide(color: theme.dividerColor)),
              ),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Row(
                    children: [
                      if (wiz.step > 0)
                        OutlinedButton(
                          onPressed:
                              wiz.isSubmitting
                                  ? null
                                  : () =>
                                      ref
                                          .read(postWizardProvider.notifier)
                                          .prevStep(),
                          child: const Text('Back'),
                        ),
                      const Spacer(),
                      if (wiz.step < 4)
                        FilledButton.icon(
                          onPressed:
                              () =>
                                  ref
                                      .read(postWizardProvider.notifier)
                                      .nextStep(),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Continue'),
                        )
                      else
                        FilledButton.icon(
                          onPressed:
                              wiz.isSubmitting
                                  ? null
                                  : () async {
                                    final created = await ref
                                        .read(postWizardProvider.notifier)
                                        .submit(status: 'active');
                                    if (created != null) {
                                      ref.invalidate(homeFeedProvider);
                                      ref.invalidate(
                                        myListingsProvider('active'),
                                      );
                                    }
                                  },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.sellOrange,
                          ),
                          icon:
                              wiz.isSubmitting
                                  ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                  : const Icon(Icons.publish_rounded),
                          label: Text(
                            wiz.editingListingId != null
                                ? 'Save changes'
                                : 'Publish listing',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosStep(PostWizardState wiz, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Add up to 8 clear photos. The first photo is your cover image—drag to reorder.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.tonalIcon(
              onPressed:
                  wiz.photos.length >= 8
                      ? null
                      : () => _pickImages(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Choose from gallery'),
            ),
            OutlinedButton.icon(
              onPressed:
                  wiz.photos.length >= 8
                      ? null
                      : () => _pickImages(ImageSource.camera),
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Take photo'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (wiz.photos.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      size: 48,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Listings with bright, clear photos sell 3× faster.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: wiz.photos.length,
            onReorder: ref.read(postWizardProvider.notifier).reorderPhotos,
            itemBuilder: (ctx, i) {
              final photo = wiz.photos[i];
              return Card(
                key: ValueKey(photo.localId),
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 58,
                      height: 58,
                      child:
                          photo.previewBytes != null
                              ? Image.memory(
                                photo.previewBytes!,
                                fit: BoxFit.cover,
                              )
                              : (photo.thumbnailUrl != null
                                  ? CachedNetworkImage(
                                    imageUrl: photo.thumbnailUrl!,
                                    fit: BoxFit.cover,
                                  )
                                  : const Icon(Icons.image)),
                    ),
                  ),
                  title: Row(
                    children: [
                      Text('Photo ${i + 1}'),
                      if (i == 0) ...[
                        const SizedBox(width: 8),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: const Text(
                            'Cover',
                            style: TextStyle(fontSize: 11),
                          ),
                          backgroundColor: theme.colorScheme.primary.withValues(
                            alpha: 0.14,
                          ),
                        ),
                      ],
                    ],
                  ),
                  subtitle:
                      photo.error != null
                          ? Text(
                            photo.error!,
                            style: TextStyle(color: theme.colorScheme.error),
                          )
                          : photo.progress < 1.0
                          ? LinearProgressIndicator(value: photo.progress)
                          : const Text('Uploaded & thumbnail ready'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Remove photo',
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed:
                            () => ref
                                .read(postWizardProvider.notifier)
                                .removePhoto(photo.localId),
                      ),
                      const Icon(Icons.drag_handle_rounded),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildCategoryDetailsStep(
    PostWizardState wiz,
    List<CategoryModel> categories,
    CategoryModel? selectedCategory,
    ThemeData theme,
  ) {
    final notifier = ref.read(postWizardProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          initialValue:
              categories.any((c) => c.id == wiz.categoryId)
                  ? wiz.categoryId
                  : null,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Category *'),
          items:
              categories
                  .map(
                    (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                  )
                  .toList(),
          onChanged:
              (id) => notifier.update(
                (s) => s.copyWith(
                  categoryId: id,
                  clearSubcategory: true,
                  attributes: const {},
                ),
              ),
        ),
        if (selectedCategory != null &&
            selectedCategory.children.isNotEmpty) ...[
          const SizedBox(height: 14),
          DropdownButtonFormField<String?>(
            initialValue:
                selectedCategory.children.any((s) => s.id == wiz.subcategoryId)
                    ? wiz.subcategoryId
                    : null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Subcategory'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('None / General'),
              ),
              ...selectedCategory.children.map(
                (s) =>
                    DropdownMenuItem<String?>(value: s.id, child: Text(s.name)),
              ),
            ],
            onChanged:
                (subId) => notifier.update(
                  (s) => s.copyWith(
                    subcategoryId: subId,
                    clearSubcategory: subId == null,
                  ),
                ),
          ),
        ],
        const SizedBox(height: 14),
        TextFormField(
          key: ValueKey('title_${wiz.hydrateVersion}'),
          initialValue: wiz.title,
          maxLength: 140,
          decoration: const InputDecoration(
            labelText: 'Title *',
            hintText: 'e.g. MacBook Pro 14" M3 Pro 512GB',
          ),
          onChanged: (v) => notifier.update((s) => s.copyWith(title: v)),
        ),
        const SizedBox(height: 10),
        TextFormField(
          key: ValueKey('desc_${wiz.hydrateVersion}'),
          initialValue: wiz.description,
          maxLines: 5,
          maxLength: 5000,
          decoration: const InputDecoration(
            labelText: 'Description *',
            hintText:
                'Describe condition, age, accessories included, pickup notes...',
          ),
          onChanged: (v) => notifier.update((s) => s.copyWith(description: v)),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                key: ValueKey('brand_${wiz.hydrateVersion}'),
                initialValue: wiz.brand,
                decoration: const InputDecoration(
                  labelText: 'Brand (optional)',
                ),
                onChanged: (v) => notifier.update((s) => s.copyWith(brand: v)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                key: ValueKey('size_${wiz.hydrateVersion}'),
                initialValue: wiz.size,
                decoration: const InputDecoration(
                  labelText: 'Size / Dimensions',
                ),
                onChanged: (v) => notifier.update((s) => s.copyWith(size: v)),
              ),
            ),
          ],
        ),

        // Dynamic Category Attributes!
        if (selectedCategory != null &&
            selectedCategory.attributes.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            '${selectedCategory.name} details',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          for (final attr in selectedCategory.attributes) ...[
            if (attr.fieldType == 'select' &&
                (attr.options?.isNotEmpty ?? false))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String?>(
                  initialValue: wiz.attributes[attr.key]?.toString(),
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: '${attr.label}${attr.isRequired ? ' *' : ''}',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Select...'),
                    ),
                    ...attr.options!.map(
                      (o) => DropdownMenuItem<String?>(
                        value: o.toString(),
                        child: Text(o.toString()),
                      ),
                    ),
                  ],
                  onChanged: (v) {
                    final next = Map<String, dynamic>.from(wiz.attributes);
                    if (v == null) {
                      next.remove(attr.key);
                    } else {
                      next[attr.key] = v;
                    }
                    notifier.update((s) => s.copyWith(attributes: next));
                  },
                ),
              )
            else if (attr.fieldType == 'boolean')
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(attr.label),
                value: wiz.attributes[attr.key] == true,
                onChanged: (v) {
                  final next = Map<String, dynamic>.from(wiz.attributes)
                    ..[attr.key] = v;
                  notifier.update((s) => s.copyWith(attributes: next));
                },
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  key: ValueKey('attr_${selectedCategory.id}_${attr.key}'),
                  initialValue: wiz.attributes[attr.key]?.toString() ?? '',
                  keyboardType:
                      attr.fieldType == 'number'
                          ? TextInputType.number
                          : TextInputType.text,
                  decoration: InputDecoration(
                    labelText:
                        '${attr.label}${attr.unit != null ? ' (${attr.unit})' : ''}${attr.isRequired ? ' *' : ''}',
                  ),
                  onChanged: (v) {
                    final next = Map<String, dynamic>.from(wiz.attributes);
                    if (v.trim().isEmpty) {
                      next.remove(attr.key);
                    } else {
                      next[attr.key] =
                          attr.fieldType == 'number'
                              ? (num.tryParse(v.trim()) ?? v.trim())
                              : v.trim();
                    }
                    notifier.update((s) => s.copyWith(attributes: next));
                  },
                ),
              ),
          ],
        ],
      ],
    );
  }

  Widget _buildPriceConditionStep(
    PostWizardState wiz,
    List<String> currencies,
    ThemeData theme,
  ) {
    final notifier = ref.read(postWizardProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 110,
              child: DropdownButtonFormField<String>(
                initialValue:
                    currencies.contains(wiz.currency) ? wiz.currency : 'USD',
                decoration: const InputDecoration(labelText: 'Currency'),
                items:
                    currencies
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                onChanged:
                    (c) => notifier.update(
                      (s) => s.copyWith(currency: c ?? 'USD'),
                    ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                key: ValueKey('price_${wiz.hydrateVersion}'),
                initialValue: wiz.priceText,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Price *',
                  hintText: '0.00',
                ),
                onChanged:
                    (v) => notifier.update((s) => s.copyWith(priceText: v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Price is negotiable'),
          subtitle: const Text(
            'Let buyers know you are open to reasonable offers',
          ),
          value: wiz.negotiable,
          onChanged: (v) => notifier.update((s) => s.copyWith(negotiable: v)),
        ),
        const SizedBox(height: 16),
        Text(
          'Condition *',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(
              value: 'new',
              label: Text('New'),
              icon: Icon(Icons.fiber_new_rounded),
            ),
            ButtonSegment(
              value: 'like_new',
              label: Text('Like New'),
              icon: Icon(Icons.auto_awesome_outlined),
            ),
            ButtonSegment(
              value: 'used',
              label: Text('Used'),
              icon: Icon(Icons.recycling_rounded),
            ),
          ],
          selected: {wiz.condition},
          onSelectionChanged:
              (sel) => notifier.update((s) => s.copyWith(condition: sel.first)),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Text('Quantity available:', style: theme.textTheme.bodyMedium),
            const SizedBox(width: 12),
            IconButton(
              onPressed:
                  wiz.quantity > 1
                      ? () => notifier.update(
                        (s) => s.copyWith(quantity: s.quantity - 1),
                      )
                      : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text(
              '${wiz.quantity}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            IconButton(
              onPressed:
                  () => notifier.update(
                    (s) => s.copyWith(quantity: s.quantity + 1),
                  ),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLocationContactStep(PostWizardState wiz, ThemeData theme) {
    final notifier = ref.read(postWizardProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                key: ValueKey('city_${wiz.hydrateVersion}'),
                initialValue: wiz.city,
                decoration: const InputDecoration(
                  labelText: 'City *',
                  prefixIcon: Icon(Icons.location_city_outlined),
                ),
                onChanged: (v) => notifier.update((s) => s.copyWith(city: v)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                key: ValueKey('region_${wiz.hydrateVersion}'),
                initialValue: wiz.region,
                decoration: const InputDecoration(labelText: 'State / Region'),
                onChanged: (v) => notifier.update((s) => s.copyWith(region: v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Seller contact info',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Your phone number is hidden from public browsing and only shown to signed-in buyers who tap "Show phone".',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        TextFormField(
          key: ValueKey('cname_${wiz.hydrateVersion}'),
          initialValue: wiz.contactName,
          decoration: const InputDecoration(
            labelText: 'Contact name *',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
          onChanged: (v) => notifier.update((s) => s.copyWith(contactName: v)),
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: ValueKey('cphone_${wiz.hydrateVersion}'),
          initialValue: wiz.contactPhone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone number (optional)',
            prefixIcon: Icon(Icons.phone_outlined),
          ),
          onChanged: (v) => notifier.update((s) => s.copyWith(contactPhone: v)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                key: ValueKey('wa_${wiz.hydrateVersion}'),
                initialValue: wiz.whatsappHandle,
                decoration: const InputDecoration(
                  labelText: 'WhatsApp (optional)',
                ),
                onChanged:
                    (v) =>
                        notifier.update((s) => s.copyWith(whatsappHandle: v)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                key: ValueKey('tg_${wiz.hydrateVersion}'),
                initialValue: wiz.telegramHandle,
                decoration: const InputDecoration(
                  labelText: 'Telegram @handle',
                  hintText: '@username',
                ),
                onChanged:
                    (v) =>
                        notifier.update((s) => s.copyWith(telegramHandle: v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: wiz.preferredContact,
          decoration: const InputDecoration(
            labelText: 'Preferred contact method',
          ),
          items: const [
            DropdownMenuItem(value: 'chat', child: Text('In-app Bazaar Chat')),
            DropdownMenuItem(value: 'phone', child: Text('Phone Call')),
            DropdownMenuItem(value: 'whatsapp', child: Text('WhatsApp')),
            DropdownMenuItem(value: 'telegram', child: Text('Telegram')),
          ],
          onChanged:
              (v) => notifier.update(
                (s) => s.copyWith(preferredContact: v ?? 'chat'),
              ),
        ),
      ],
    );
  }

  Widget _buildReviewStep(
    PostWizardState wiz,
    CategoryModel? selectedCategory,
    ThemeData theme,
  ) {
    final price = double.tryParse(wiz.priceText.trim()) ?? 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Review your listing',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            if (wiz.photos.isNotEmpty)
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: wiz.photos.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final p = wiz.photos[i];
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 100,
                        height: 100,
                        child:
                            p.previewBytes != null
                                ? Image.memory(
                                  p.previewBytes!,
                                  fit: BoxFit.cover,
                                )
                                : (p.thumbnailUrl != null
                                    ? CachedNetworkImage(
                                      imageUrl: p.thumbnailUrl!,
                                      fit: BoxFit.cover,
                                    )
                                    : const Icon(Icons.image)),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            Text(
              formatPrice(price, wiz.currency),
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              wiz.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(wiz.description),
            const Divider(height: 24),
            _ReviewLine('Category', selectedCategory?.name ?? '—'),
            _ReviewLine('Condition', formatCondition(wiz.condition)),
            _ReviewLine('Negotiable', wiz.negotiable ? 'Yes' : 'Fixed price'),
            _ReviewLine(
              'Location',
              wiz.region.isNotEmpty ? '${wiz.city}, ${wiz.region}' : wiz.city,
            ),
            _ReviewLine(
              'Contact',
              '${wiz.contactName} (${wiz.preferredContact})',
            ),
            for (final entry in wiz.attributes.entries)
              _ReviewLine(
                entry.key.replaceAll('_', ' '),
                entry.value.toString(),
              ),
          ],
        ),
      ),
    );
  }
}

class _ReviewLine extends StatelessWidget {
  final String label;
  final String value;
  const _ReviewLine(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
