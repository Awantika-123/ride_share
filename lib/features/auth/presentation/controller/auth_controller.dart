import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/features/auth/data/repo/auth_repo.dart';

class AuthController extends BaseController {
  AuthController({required this.repo});

  final AuthRepo repo;
}
