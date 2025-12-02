import 'package:hive/hive.dart';

part 'activity_model.g.dart';

@HiveType(typeId: 1)
class ActivityModel {
  @HiveField(0)
  String id;

  @HiveField(1)
  double lat;

  @HiveField(2)
  double lng;


  @HiveField(3)
  String imagePath;


  @HiveField(4)
  String? imageUrl;

  @HiveField(5)
  String timestamp;

  ActivityModel({
    required this.id,
    required this.lat,
    required this.lng,
    required this.imagePath,
    required this.timestamp,
    this.imageUrl,
  });


  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] ?? "",
      lat: double.tryParse(json['latitude'].toString()) ?? 0.0,
      lng: double.tryParse(json['longitude'].toString()) ?? 0.0,
      timestamp: json['timestamp'] ?? "",


      imagePath: json['imagePath'] ?? "",


      imageUrl: json['imageUrl'],
    );
  }


  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "latitude": lat.toString(),
      "longitude": lng.toString(),
      "timestamp": timestamp,
      "imageUrl": imageUrl,
      "imagePath": imagePath,
    };
  }


  String fullImageUrl(String baseUrl) {
    if (imageUrl == null) return "";
    return "$baseUrl$imageUrl";
  }
}
