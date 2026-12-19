import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/features/init/data/repo/init_repo.dart';

class InitController extends BaseController {
  InitController({required this.repo});

  final InitRepo repo;
}
