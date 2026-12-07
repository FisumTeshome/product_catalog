import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/category_model.dart';
import '../../../shared/models/community_model.dart';
import '../../../shared/models/listing_model.dart';
import '../../../shared/models/user_model.dart';

class AdminRepository {
  final ApiClient _api;
  AdminRepository(this._api);

  Future<AdminStatsModel> fetchStats() async {
    final resp = await _api.get<Map<String, dynamic>>('/admin/stats');
    return AdminStatsModel.fromJson(resp.data!);
  }

  Future<List<ReportModel>> fetchReports({String status = 'open'}) async {
    final resp = await _api.get<List<dynamic>>(
      '/admin/reports',
      queryParameters: {'status': status},
    );
    return (resp.data ?? [])
        .map((e) => ReportModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> resolveReport({
    required String reportId,
    required String status,
    String? resolutionNote,
    bool removeListing = false,
    bool banUser = false,
  }) async {
    await _api.post<void>(
      '/admin/reports/$reportId/resolve',
      data: {
        'status': status,
        if (resolutionNote != null) 'resolution_note': resolutionNote,
        'remove_listing': removeListing,
        'ban_user': banUser,
      },
    );
  }

  Future<List<ListingSummary>> fetchListings({String status = 'all'}) async {
    final resp = await _api.get<List<dynamic>>(
      '/admin/listings',
      queryParameters: {'status': status},
    );
    return (resp.data ?? [])
        .map((e) => ListingSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> updateListingStatus(
    String listingId,
    String status, {
    String? reason,
  }) async {
    await _api.patch<void>(
      '/admin/listings/$listingId',
      data: {'status': status, if (reason != null) 'reason': reason},
    );
  }

  Future<List<UserPrivate>> fetchUsers() async {
    final resp = await _api.get<List<dynamic>>('/admin/users');
    return (resp.data ?? [])
        .map((e) => UserPrivate.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> updateUser(
    String userId, {
    bool? isBanned,
    bool? isVerifiedSeller,
  }) async {
    await _api.patch<void>(
      '/admin/users/$userId',
      data: {
        if (isBanned != null) 'is_banned': isBanned,
        if (isVerifiedSeller != null) 'is_verified_seller': isVerifiedSeller,
      },
    );
  }

  Future<CategoryModel> createCategory({
    required String slug,
    required String name,
    String icon = 'category',
  }) async {
    final resp = await _api.post<Map<String, dynamic>>(
      '/admin/categories',
      data: {'slug': slug, 'name': name, 'icon': icon},
    );
    return CategoryModel.fromJson(resp.data!);
  }
}

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(apiClientProvider)),
);
