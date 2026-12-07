import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/listing_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../listings/data/listings_repository.dart';

class WizardPhotoItem {
  final String localId;
  final String? serverId;
  final String? url;
  final String? thumbnailUrl;
  final Uint8List? previewBytes;
  final double progress;
  final String? error;

  const WizardPhotoItem({
    required this.localId,
    this.serverId,
    this.url,
    this.thumbnailUrl,
    this.previewBytes,
    this.progress = 1.0,
    this.error,
  });

  bool get isUploaded => serverId != null;

  WizardPhotoItem copyWith({
    String? serverId,
    String? url,
    String? thumbnailUrl,
    double? progress,
    String? error,
    bool clearError = false,
  }) {
    return WizardPhotoItem(
      localId: localId,
      serverId: serverId ?? this.serverId,
      url: url ?? this.url,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      previewBytes: previewBytes,
      progress: progress ?? this.progress,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class PostWizardState {
  final int step; // 0..4
  final int hydrateVersion;
  final String? editingListingId;
  final List<WizardPhotoItem> photos;
  final String? categoryId;
  final String? subcategoryId;
  final String title;
  final String description;
  final String brand;
  final String size;
  final int quantity;
  final Map<String, dynamic> attributes;
  final String priceText;
  final String currency;
  final String condition;
  final bool negotiable;
  final String city;
  final String region;
  final String contactName;
  final String contactPhone;
  final String whatsappHandle;
  final String telegramHandle;
  final String preferredContact;
  final bool isSubmitting;
  final String? error;
  final ListingDetail? publishedListing;

  const PostWizardState({
    this.step = 0,
    this.hydrateVersion = 0,
    this.editingListingId,
    this.photos = const [],
    this.categoryId,
    this.subcategoryId,
    this.title = '',
    this.description = '',
    this.brand = '',
    this.size = '',
    this.quantity = 1,
    this.attributes = const {},
    this.priceText = '',
    this.currency = 'USD',
    this.condition = 'used',
    this.negotiable = false,
    this.city = '',
    this.region = '',
    this.contactName = '',
    this.contactPhone = '',
    this.whatsappHandle = '',
    this.telegramHandle = '',
    this.preferredContact = 'chat',
    this.isSubmitting = false,
    this.error,
    this.publishedListing,
  });

  PostWizardState copyWith({
    int? step,
    int? hydrateVersion,
    String? editingListingId,
    List<WizardPhotoItem>? photos,
    String? categoryId,
    String? subcategoryId,
    bool clearSubcategory = false,
    String? title,
    String? description,
    String? brand,
    String? size,
    int? quantity,
    Map<String, dynamic>? attributes,
    String? priceText,
    String? currency,
    String? condition,
    bool? negotiable,
    String? city,
    String? region,
    String? contactName,
    String? contactPhone,
    String? whatsappHandle,
    String? telegramHandle,
    String? preferredContact,
    bool? isSubmitting,
    String? error,
    bool clearError = false,
    ListingDetail? publishedListing,
  }) {
    return PostWizardState(
      step: step ?? this.step,
      hydrateVersion: hydrateVersion ?? this.hydrateVersion,
      editingListingId: editingListingId ?? this.editingListingId,
      photos: photos ?? this.photos,
      categoryId: categoryId ?? this.categoryId,
      subcategoryId:
          clearSubcategory ? null : (subcategoryId ?? this.subcategoryId),
      title: title ?? this.title,
      description: description ?? this.description,
      brand: brand ?? this.brand,
      size: size ?? this.size,
      quantity: quantity ?? this.quantity,
      attributes: attributes ?? this.attributes,
      priceText: priceText ?? this.priceText,
      currency: currency ?? this.currency,
      condition: condition ?? this.condition,
      negotiable: negotiable ?? this.negotiable,
      city: city ?? this.city,
      region: region ?? this.region,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      whatsappHandle: whatsappHandle ?? this.whatsappHandle,
      telegramHandle: telegramHandle ?? this.telegramHandle,
      preferredContact: preferredContact ?? this.preferredContact,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: clearError ? null : (error ?? this.error),
      publishedListing: publishedListing ?? this.publishedListing,
    );
  }

  /// Validates the current step and returns an inline error message, or null if valid.
  String? validateStep(int targetStep) {
    switch (targetStep) {
      case 0:
        if (photos.any((p) => p.progress < 1.0 && p.error == null)) {
          return 'Please wait for image uploads to finish.';
        }
        return null;
      case 1:
        if (categoryId == null) return 'Select a category.';
        if (title.trim().length < 4) {
          return 'Title must be at least 4 characters.';
        }
        if (description.trim().length < 10) {
          return 'Description must be at least 10 characters.';
        }
        return null;
      case 2:
        final parsed = double.tryParse(priceText.trim());
        if (parsed == null || parsed < 0) {
          return 'Enter a valid non-negative price.';
        }
        return null;
      case 3:
        if (city.trim().length < 2) return 'Enter your city.';
        if (contactName.trim().length < 2) return 'Enter a contact name.';
        return null;
      default:
        return null;
    }
  }
}

class PostWizardNotifier extends Notifier<PostWizardState> {
  @override
  PostWizardState build() {
    final user = ref.read(authProvider).user;
    return PostWizardState(
      contactName: user?.fullName ?? '',
      contactPhone: user?.phone ?? '',
      city: user?.city ?? '',
    );
  }

  Future<void> restoreDraftOrEdit(String? editId) async {
    if (editId != null && editId.isNotEmpty) {
      try {
        final detail = await ref
            .read(listingsRepositoryProvider)
            .fetchListingDetail(editId);
        state = PostWizardState(
          hydrateVersion: state.hydrateVersion + 1,
          editingListingId: detail.id,
          photos:
              detail.images
                  .map(
                    (img) => WizardPhotoItem(
                      localId: img.id,
                      serverId: img.id,
                      url: img.url,
                      thumbnailUrl: img.thumbnailUrl,
                    ),
                  )
                  .toList(),
          categoryId: detail.categoryId,
          subcategoryId: detail.subcategoryId,
          title: detail.title,
          description: detail.description,
          brand: detail.brand ?? '',
          size: detail.size ?? '',
          quantity: detail.quantity,
          attributes: Map<String, dynamic>.from(detail.attributes),
          priceText: detail.price.toStringAsFixed(
            detail.price % 1 == 0 ? 0 : 2,
          ),
          currency: detail.currency,
          condition: detail.condition,
          negotiable: detail.negotiable,
          city: detail.city,
          region: detail.region ?? '',
          contactName: detail.contactName,
          contactPhone: detail.contactPhone ?? '',
          whatsappHandle: detail.whatsappHandle ?? '',
          telegramHandle: detail.telegramHandle ?? '',
          preferredContact: detail.preferredContact,
        );
        return;
      } catch (e) {
        state = state.copyWith(error: e.toString());
        return;
      }
    }

    final draft = await ref.read(localCacheProvider).readPostDraft();
    if (draft != null) {
      state = state.copyWith(
        hydrateVersion: state.hydrateVersion + 1,
        categoryId: draft['category_id'] as String?,
        subcategoryId: draft['subcategory_id'] as String?,
        title: (draft['title'] as String?) ?? '',
        description: (draft['description'] as String?) ?? '',
        brand: (draft['brand'] as String?) ?? '',
        size: (draft['size'] as String?) ?? '',
        priceText: (draft['price'] as String?) ?? '',
        currency: (draft['currency'] as String?) ?? 'USD',
        condition: (draft['condition'] as String?) ?? 'used',
        negotiable: draft['negotiable'] == true,
        city: (draft['city'] as String?) ?? state.city,
        region: (draft['region'] as String?) ?? '',
        contactName: (draft['contact_name'] as String?) ?? state.contactName,
        contactPhone: (draft['contact_phone'] as String?) ?? state.contactPhone,
        whatsappHandle: (draft['whatsapp_handle'] as String?) ?? '',
        telegramHandle: (draft['telegram_handle'] as String?) ?? '',
        preferredContact: (draft['preferred_contact'] as String?) ?? 'chat',
        attributes: Map<String, dynamic>.from(
          (draft['attributes'] as Map?) ?? const {},
        ),
      );
    }
  }

  void update(PostWizardState Function(PostWizardState) updater) {
    state = updater(state).copyWith(clearError: true);
    _autosaveDraft();
  }

  Future<void> _autosaveDraft() async {
    if (state.editingListingId != null) return;
    await ref.read(localCacheProvider).savePostDraft({
      'category_id': state.categoryId,
      'subcategory_id': state.subcategoryId,
      'title': state.title,
      'description': state.description,
      'brand': state.brand,
      'size': state.size,
      'price': state.priceText,
      'currency': state.currency,
      'condition': state.condition,
      'negotiable': state.negotiable,
      'city': state.city,
      'region': state.region,
      'contact_name': state.contactName,
      'contact_phone': state.contactPhone,
      'whatsapp_handle': state.whatsappHandle,
      'telegram_handle': state.telegramHandle,
      'preferred_contact': state.preferredContact,
      'attributes': state.attributes,
    });
  }

  Future<void> addAndUploadPhoto({
    required Uint8List bytes,
    required String filename,
  }) async {
    if (state.photos.length >= 8) {
      state = state.copyWith(error: 'Maximum 8 photos per listing.');
      return;
    }
    final localId = 'local_${DateTime.now().microsecondsSinceEpoch}';
    final placeholder = WizardPhotoItem(
      localId: localId,
      previewBytes: bytes,
      progress: 0.05,
    );
    state = state.copyWith(
      photos: [...state.photos, placeholder],
      clearError: true,
    );

    try {
      final result = await ref
          .read(listingsRepositoryProvider)
          .uploadImage(
            rawBytes: bytes,
            filename: filename,
            purpose: 'listing',
            onProgress: (p) {
              state = state.copyWith(
                photos:
                    state.photos
                        .map(
                          (item) =>
                              item.localId == localId
                                  ? item.copyWith(progress: p)
                                  : item,
                        )
                        .toList(),
              );
            },
          );
      state = state.copyWith(
        photos:
            state.photos
                .map(
                  (item) =>
                      item.localId == localId
                          ? item.copyWith(
                            serverId: result.id,
                            url: result.url,
                            thumbnailUrl: result.thumbnailUrl,
                            progress: 1.0,
                          )
                          : item,
                )
                .toList(),
      );
    } catch (e) {
      state = state.copyWith(
        photos:
            state.photos
                .map(
                  (item) =>
                      item.localId == localId
                          ? item.copyWith(error: e.toString())
                          : item,
                )
                .toList(),
      );
    }
  }

  void reorderPhotos(int oldIndex, int newIndex) {
    final list = List<WizardPhotoItem>.from(state.photos);
    if (newIndex > oldIndex) newIndex--;
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    state = state.copyWith(photos: list);
  }

  Future<void> removePhoto(String localId) async {
    final matches = state.photos.where((p) => p.localId == localId).toList();
    final target = matches.isEmpty ? null : matches.first;
    state = state.copyWith(
      photos: state.photos.where((p) => p.localId != localId).toList(),
    );
    if (target?.serverId != null && state.editingListingId == null) {
      try {
        await ref
            .read(listingsRepositoryProvider)
            .deleteUploadedImage(target!.serverId!);
      } catch (_) {
        // Ignore orphan cleanup failure
      }
    }
  }

  bool nextStep() {
    final validationError = state.validateStep(state.step);
    if (validationError != null) {
      state = state.copyWith(error: validationError);
      return false;
    }
    if (state.step < 4) {
      state = state.copyWith(step: state.step + 1, clearError: true);
    }
    return true;
  }

  void prevStep() {
    if (state.step > 0) {
      state = state.copyWith(step: state.step - 1, clearError: true);
    }
  }

  Future<ListingDetail?> submit({required String status}) async {
    if (status == 'active') {
      for (var s = 0; s <= 3; s++) {
        final err = state.validateStep(s);
        if (err != null) {
          state = state.copyWith(step: s, error: err);
          return null;
        }
      }
    }
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final payload = <String, dynamic>{
        'category_id': state.categoryId,
        if (state.subcategoryId != null) 'subcategory_id': state.subcategoryId,
        'title': state.title.trim(),
        'description': state.description.trim(),
        'price': double.tryParse(state.priceText.trim()) ?? 0.0,
        'currency': state.currency,
        'negotiable': state.negotiable,
        'condition': state.condition,
        'quantity': state.quantity,
        if (state.brand.trim().isNotEmpty) 'brand': state.brand.trim(),
        if (state.size.trim().isNotEmpty) 'size': state.size.trim(),
        'attributes': state.attributes,
        'city': state.city.trim(),
        if (state.region.trim().isNotEmpty) 'region': state.region.trim(),
        'contact_name': state.contactName.trim(),
        if (state.contactPhone.trim().isNotEmpty)
          'contact_phone': state.contactPhone.trim(),
        if (state.whatsappHandle.trim().isNotEmpty)
          'whatsapp_handle': state.whatsappHandle.trim(),
        if (state.telegramHandle.trim().isNotEmpty)
          'telegram_handle': state.telegramHandle.trim(),
        'preferred_contact': state.preferredContact,
        'status': status,
        'image_ids':
            state.photos
                .where((p) => p.serverId != null)
                .map((p) => p.serverId!)
                .toList(),
      };

      final repo = ref.read(listingsRepositoryProvider);
      final result =
          state.editingListingId != null
              ? await repo.updateListing(state.editingListingId!, payload)
              : await repo.createListing(payload);

      await ref.read(localCacheProvider).clearPostDraft();
      state = state.copyWith(isSubmitting: false, publishedListing: result);
      return result;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: e.toString());
      return null;
    }
  }

  void reset() {
    final user = ref.read(authProvider).user;
    state = PostWizardState(
      contactName: user?.fullName ?? '',
      contactPhone: user?.phone ?? '',
      city: user?.city ?? '',
    );
  }
}

final postWizardProvider =
    NotifierProvider<PostWizardNotifier, PostWizardState>(
      PostWizardNotifier.new,
    );
