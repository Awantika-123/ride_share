import 'package:get/get.dart';
import 'package:rides_sharing/base/base_repository.dart';
import 'package:rides_sharing/core/network/api_constants.dart';
import 'package:rides_sharing/core/network/api_services.dart';
import 'package:rides_sharing/features/init/data/model/init_model.dart';

abstract class InitRepo extends BaseRepository {
  Future<ResponseModel> fetchAppConfig();
  Future<List<FaqItemModel>> fetchFaqs();
  Future<CmsPageModel> fetchCmsPage(String slug);
}

class InitRepoImpl implements InitRepo {
  final api = Get.find<ApiServices>();

  @override
  Future<ResponseModel> fetchAppConfig() {
    return api.get(ApiConstants.config, isUserRequired: false);
  }

  @override
  Future<List<FaqItemModel>> fetchFaqs() async {
    final response = await api.get(ApiConstants.faqs, isUserRequired: false);
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to fetch FAQs.',
      );
    }

    final raw = response.data;
    final dynamic items = raw is Map ? (raw['items'] ?? raw['faqs']) : raw;
    if (items is! List) {
      throw Exception('Invalid FAQs response format.');
    }

    return items
        .whereType<Map>()
        .map((e) => FaqItemModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<CmsPageModel> fetchCmsPage(String slug) async {
    final response = await api.get(
      ApiConstants.cmsPage(slug),
      isUserRequired: false,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to fetch page.',
      );
    }

    if (response.data is! Map) {
      throw Exception('Invalid CMS page response format.');
    }

    return CmsPageModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }
}
