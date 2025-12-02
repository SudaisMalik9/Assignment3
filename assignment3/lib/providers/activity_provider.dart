import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../data/models/activity_model.dart';
import '../data/repositories/activity_repository.dart';

class ActivityProvider with ChangeNotifier {
  final ActivityRepository repository = ActivityRepository();
  final Box<ActivityModel> localBox = Hive.box<ActivityModel>('activities');

  List<ActivityModel> activities = [];

  bool isLoading = false;
  bool isSaving = false;
  bool isDeleting = false;


  Future<void> loadActivities() async {
    isLoading = true;
    notifyListeners();


    activities = localBox.values.toList();


    try {
      List<ActivityModel> remote = await repository.fetchActivities();


      activities = [
        ...remote,
        ...activities.where((x) => !remote.any((r) => r.id == x.id)),
      ];
    } catch (e) {
      print("⚠ No Internet — showing local activities");
    }

    notifyListeners();
    isLoading = false;
  }


  Future<void> addActivity(ActivityModel model, File? imageFile) async {
    isSaving = true;
    notifyListeners();


    localBox.add(model);

    // Keep only last 5
    if (localBox.length > 5) {
      localBox.deleteAt(0);
    }


    activities.insert(0, model);
    notifyListeners();


    try {
      await repository.createActivity(model, imageFile);

      print("✔ Activity synced with server");


      await loadActivities();
    } catch (e) {
      print("⚠ Activity saved locally but NOT synced.");
    }

    isSaving = false;
    notifyListeners();
  }


  Future<void> deleteActivity(String id) async {
    isDeleting = true;
    notifyListeners();


    final index = localBox.values.toList().indexWhere((a) => a.id == id);
    if (index != -1) {
      localBox.deleteAt(index);
    }


    activities.removeWhere((a) => a.id == id);
    notifyListeners();


    try {
      await repository.removeActivity(id);
      print("✔ Deleted from server");
    } catch (e) {
      print("⚠ Deleted locally but NOT synced.");
    }

    isDeleting = false;
    notifyListeners();
  }
}
