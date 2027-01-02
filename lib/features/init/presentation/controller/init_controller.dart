import 'package:get/get.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/features/init/data/model/init_model.dart';
import 'package:rides_sharing/features/init/data/repo/init_repo.dart';

class InitController extends BaseController {
  InitController({required this.repo});

  final InitRepo repo;

  final Rx<InitModel?> config = Rx<InitModel?>(null);
  final RxList<FaqItemModel> faqs = <FaqItemModel>[].obs;
  final Rxn<CmsPageModel> cmsPage = Rxn<CmsPageModel>();
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Seed immediately with last persisted config while refreshing from API.
    config.value = session.appConfig.value;
    if (config.value != null && config.value!.appName.isNotEmpty) {
      appName.value = config.value!.appName;
    }
    _bootstrapSplash();
  }

  Future<void> _bootstrapSplash() async {
    await onAppOpen();
    await fetchConfig();
    await checkForInAppUpdate();
    await Future.delayed(const Duration(milliseconds: 450));
    Get.offAllNamed(session.isLoggedIn ? AppRoutes.main : AppRoutes.auth);
  }

  Future<InitModel?> fetchConfig() async {
    startLoading();
    errorMessage.value = '';
    try {
      final response = await repo.fetchAppConfig();
      if (response.status && response.data is Map) {
        final parsed = InitModel.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
        await session.setAppConfig(parsed);
        config.value = parsed;
        if (parsed.appName.isNotEmpty) {
          appName.value = parsed.appName;
        }
        return parsed;
      }

      errorMessage.value = response.message;
      printMessage('⚠️ fetchConfig failed: ${errorMessage.value}');
      return null;
    } catch (e) {
      errorMessage.value = 'Unable to load app configuration.';
      printMessage('⚠️ fetchConfig exception: $e');
      return null;
    } finally {
      stopLoading();
    }
  }

  Future<List<FaqItemModel>> fetchFaqs() async {
    errorMessage.value = '';
    try {
      final items = await repo.fetchFaqs();
      faqs.assignAll(items);
      return items;
    } on Exception catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      printMessage('⚠️ fetchFaqs error: ${errorMessage.value}');
      return <FaqItemModel>[];
    }
  }

  Future<CmsPageModel?> fetchCmsPage(String slug) async {
    errorMessage.value = '';
    startLoading();
    try {
      final page = await repo.fetchCmsPage(slug);
      cmsPage.value = page;
      return page;
    } on Exception catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      printMessage('⚠️ fetchCmsPage($slug) error: ${errorMessage.value}');
      return null;
    } finally {
      stopLoading();
    }
  }
}
