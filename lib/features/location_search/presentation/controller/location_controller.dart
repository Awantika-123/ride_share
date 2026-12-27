import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/features/location_search/data/model/location_item.dart';
import 'package:rides_sharing/features/location_search/data/repo/location_search_repo.dart';

class LocationController extends BaseController {
  LocationController({required this.repo});

  static const String _prefsRecentsKey = 'recent_locations_v1';

  final LocationSearchRepo repo;

  late final LocationSearchArgs args;
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  final RxString query = ''.obs;
  final RxList<LocationItem> results = <LocationItem>[].obs;
  final RxList<LocationItem> recentLocations = <LocationItem>[].obs;
  final RxBool isSearching = false.obs;
  final RxString errorMessage = ''.obs;

  Timer? _debounce;
  int _requestId = 0;

  bool get showIdleSections => query.value.isEmpty;

  bool get hasExactMatch {
    final q = query.value.toLowerCase();
    return results.any(
      (item) =>
          item.fullLabel.toLowerCase() == q || item.city.toLowerCase() == q,
    );
  }

  bool get showCustomOption =>
      query.value.length >= 2 &&
      !isSearching.value &&
      errorMessage.value.isEmpty &&
      !hasExactMatch;

  String get activeSearchTerm => query.value;

  @override
  void onInit() {
    super.onInit();
    args = LocationSearchArgs.fromDynamic(Get.arguments);
    _restoreRecents();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    searchController.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }

  void _restoreRecents() {
    try {
      final raw = session.preferences.getString(_prefsRecentsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final items = decoded
              .whereType<Map>()
              .map((e) => LocationItem.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          LocationSearchData.setRecents(items);
        }
      }
    } catch (e) {
      printMessage('⚠️ Failed to restore recent locations: $e');
    }
    recentLocations.assignAll(LocationSearchData.recentLocations);
  }

  void _persistRecents() {
    try {
      final encoded = jsonEncode(
        LocationSearchData.recentLocations.map((e) => e.toJson()).toList(),
      );
      session.preferences.setString(_prefsRecentsKey, encoded);
    } catch (e) {
      printMessage('⚠️ Failed to persist recent locations: $e');
    }
  }

  void onQueryChanged(String value) {
    final trimmed = value.trim();
    query.value = trimmed;

    _debounce?.cancel();
    if (trimmed.isEmpty) {
      _resetSearchResults();
      return;
    }

    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => fetchLocations(trimmed),
    );
  }

  void clearQuery() {
    _debounce?.cancel();
    searchController.clear();
    query.value = '';
    _resetSearchResults();
    searchFocusNode.requestFocus();
  }

  Future<void> fetchLocations(String term) async {
    final trimmed = term.trim();
    if (trimmed.isEmpty) {
      _resetSearchResults();
      return;
    }

    final currentRequestId = ++_requestId;
    isSearching.value = true;
    errorMessage.value = '';

    try {
      final items = await repo.autocompleteLocations(trimmed);
      if (currentRequestId != _requestId) return;
      results.assignAll(items);
    } on Exception catch (e) {
      if (currentRequestId != _requestId) return;
      results.clear();
      errorMessage.value = _cleanErrorMessage(e);
      printMessage('⚠️ Location autocomplete error: ${errorMessage.value}');
    } finally {
      if (currentRequestId == _requestId) {
        isSearching.value = false;
      }
    }
  }

  void retrySearch() {
    final term = activeSearchTerm;
    if (term.isNotEmpty) {
      fetchLocations(term);
    }
  }

  void selectLocation(BuildContext context, LocationItem item) {
    LocationSearchData.addRecent(item);
    recentLocations.assignAll(LocationSearchData.recentLocations);
    _persistRecents();
    FocusScope.of(context).unfocus();
    Get.back(result: item);
  }

  void submitCustomQuery(BuildContext context) {
    final q = query.value.trim();
    if (q.isEmpty) return;
    final exactMatch = results.firstWhereOrNull(
      (item) => item.fullLabel.toLowerCase() == q.toLowerCase(),
    );
    selectLocation(context, exactMatch ?? LocationItem.custom(q));
  }

  void clearRecents() {
    LocationSearchData.clearRecents();
    recentLocations.clear();
    session.preferences.remove(_prefsRecentsKey);
  }

  bool isSameAsOpposite(LocationItem item) {
    final opp = args.oppositeLocation?.trim().toLowerCase();
    if (opp == null || opp.isEmpty) return false;
    return item.fullLabel.toLowerCase() == opp;
  }

  void _resetSearchResults() {
    _requestId++;
    isSearching.value = false;
    errorMessage.value = '';
    results.clear();
  }

  String _cleanErrorMessage(Exception e) {
    final raw = e.toString();
    const prefix = 'Exception: ';
    return raw.startsWith(prefix) ? raw.substring(prefix.length) : raw;
  }
}
