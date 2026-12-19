import 'package:rides_sharing/base/base_data_model.dart';

class InitModel extends BaseDataModel {
  InitModel();

  factory InitModel.fromJson(Map<String, dynamic> json) {
    return InitModel();
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{};
  }
}
