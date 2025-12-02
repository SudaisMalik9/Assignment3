import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/activity_model.dart';

class ApiService {
  final String baseUrl = "http://10.0.2.2:3000";

  Future<List<ActivityModel>> getActivities() async {
    final response = await http.get(Uri.parse("$baseUrl/activities"));
    final List<dynamic> data = jsonDecode(response.body);
    return data.map((e) => ActivityModel.fromJson(e)).toList();
  }

  Future<ActivityModel> addActivity(ActivityModel activity) async {
    final response = await http.post(
      Uri.parse("$baseUrl/activities"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(activity.toJson()),
    );
    return ActivityModel.fromJson(jsonDecode(response.body));
  }

  Future<void> deleteActivity(String id) async {
    await http.delete(Uri.parse("$baseUrl/activities/$id"));
  }
}
