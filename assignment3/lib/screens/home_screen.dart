import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Position? currentPosition;

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  Future<void> getLocation() async {
    await Geolocator.requestPermission();
    Geolocator.getPositionStream().listen((pos) {
      setState(() => currentPosition = pos);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("SmartTracker")),
      body: currentPosition == null
          ? Center(child: CircularProgressIndicator())
          : GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(currentPosition!.latitude, currentPosition!.longitude),
          zoom: 16,
        ),
        markers: {
          Marker(
            markerId: MarkerId("me"),
            position: LatLng(currentPosition!.latitude, currentPosition!.longitude),
          )
        },
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: "camera",
            onPressed: () {
              Navigator.pushNamed(context, '/camera');
            },
            child: Icon(Icons.camera_alt),
          ),
          SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "history",
            onPressed: () {
              Navigator.pushNamed(context, '/history');
            },
            child: Icon(Icons.history),
          ),
        ],
      ),
    );
  }
}
