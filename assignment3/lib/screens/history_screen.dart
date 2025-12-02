import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/activity_provider.dart';
import '../data/models/activity_model.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ActivityProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Activity History")),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.activities.isEmpty
          ? const Center(
        child: Text(
          "No activity records found.",
          style: TextStyle(fontSize: 16),
        ),
      )
          : ListView.separated(
        itemCount: provider.activities.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final a = provider.activities[index];

          return ListTile(
            leading: _buildThumbnail(a),
            title: Text(
              a.timestamp,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              "Lat: ${a.lat.toStringAsFixed(5)}, "
                  "Lng: ${a.lng.toStringAsFixed(5)}",
            ),
            trailing: provider.isDeleting
                ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                provider.deleteActivity(a.id);
              },
            ),
          );
        },
      ),
    );
  }


  Widget _buildThumbnail(ActivityModel a) {
    // 1. If local file exists → show local image
    if (a.imagePath.isNotEmpty) {
      final file = File(a.imagePath);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            file,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
          ),
        );
      }
    }


    if (a.imageUrl != null && a.imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          "http://10.0.2.2:3000${a.imageUrl}",
          width: 60,
          height: 60,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
          const Icon(Icons.broken_image, size: 40),
        ),
      );
    }


    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.image_not_supported),
    );
  }
}
