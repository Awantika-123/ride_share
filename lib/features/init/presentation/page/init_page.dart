import 'package:flutter/material.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/features/init/presentation/controller/init_controller.dart';

class InitPage extends BaseWidget<InitController> {
  const InitPage({super.key});

  @override
  String? get title => 'Init';

  @override
  Widget buildBody(BuildContext context) {
    return const SizedBox.shrink();
  }
}
