import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../models/activity_model.dart';

class ActivityRepository {

  final String serverUrl = "http://10.0.2.2:3000";


  Future<List<ActivityModel>> fetchActivities() async {
    final url = Uri.parse("$serverUrl/activities");

    final response = await http.get(url, headers: {
      "Accept": "application/json",
    });

    if (response.statusCode != 200) {
      throw Exception("Failed to load activities");
    }

    final List list = jsonDecode(response.body);

    return list.map((json) => ActivityModel.fromJson(json)).toList();
  }


  Future<ActivityModel> createActivity(
      ActivityModel model, File? imageFile) async {

    final url = Uri.parse("$serverUrl/activities");

    var request = http.MultipartRequest("POST", url);


    request.fields['id'] = model.id;
    request.fields['latitude'] = model.lat.toString();
    request.fields['longitude'] = model.lng.toString();
    request.fields['timestamp'] = model.timestamp;


    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath("image", imageFile.path),
      );
    }

    var streamedResponse = await request.send();
    var responseBody = await streamedResponse.stream.bytesToString();

    if (streamedResponse.statusCode == 201) {
      var json = jsonDecode(responseBody);

      // Return new server object including server imageUrl
      return ActivityModel.fromJson(json);
    }

    print(" Server rejected upload: $responseBody");
    throw Exception("Failed to upload activity");
  }


  Future<void> removeActivity(String id) async {
    final url = Uri.parse("$serverUrl/activities/$id");

    final response = await http.delete(url);

    if (response.statusCode != 200) {
      throw Exception("Failed to delete activity");
    }
  }
}
