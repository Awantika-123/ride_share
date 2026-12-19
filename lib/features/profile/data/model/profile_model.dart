import 'package:rides_sharing/base/base_data_model.dart';

class ProfileModel extends BaseDataModel {
  ProfileModel();

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel();
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{};
  }
}
