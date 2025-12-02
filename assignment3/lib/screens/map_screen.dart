import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Position? _position;
  GoogleMapController? _mapController;
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }


  Future<void> _initLocation() async {
    try {

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _errorMessage = "Location services are disabled.";
          _loading = false;
        });
        return;
      }


      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _errorMessage =
          "Location permission permanently denied. Enable it in settings.";
          _loading = false;
        });
        return;
      }


      final pos = await Geolocator.getCurrentPosition();
      setState(() {
        _position = pos;
        _loading = false;
      });


      Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 3, // smoother updates
        ),
      ).listen((pos) {
        _position = pos;

        if (_mapController != null) {
          _mapController!.animateCamera(
            CameraUpdate.newLatLng(
              LatLng(pos.latitude, pos.longitude),
            ),
          );
        }

        if (mounted) setState(() {});
      });
    } catch (e) {
      setState(() {
        _errorMessage = "Failed to get location: $e";
        _loading = false;
      });
    }
  }


  void _centerMap() {
    if (_mapController == null || _position == null) return;

    _mapController!.animateCamera(
      CameraUpdate.newLatLng(
        LatLng(_position!.latitude, _position!.longitude),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Live Map")),


      body: _loading
          ? const Center(child: CircularProgressIndicator())


          : _errorMessage != null
          ? Center(
        child: Text(
          _errorMessage!,
          style: const TextStyle(fontSize: 16, color: Colors.red),
          textAlign: TextAlign.center,
        ),
      )


          : GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(_position!.latitude, _position!.longitude),
          zoom: 16,
        ),
        onMapCreated: (controller) => _mapController = controller,
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: true,

        markers: {
          Marker(
            markerId: const MarkerId("me"),
            position:
            LatLng(_position!.latitude, _position!.longitude),
            infoWindow: const InfoWindow(title: "You are here"),
          ),
        },
      ),


      floatingActionButton: FloatingActionButton(
        onPressed: _centerMap,
        child: const Icon(Icons.my_location),
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
