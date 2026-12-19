import 'package:rides_sharing/base/base_data_model.dart';

class PublishRideModel extends BaseDataModel {
  PublishRideModel();

  factory PublishRideModel.fromJson(Map<String, dynamic> json) {
    return PublishRideModel();
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{};
  }
}
