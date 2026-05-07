import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../services/api.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController mapController = MapController();

  LatLng? userLocation;
  LatLng? selectedLocation;

  List complaints = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    initMap();
  }

  Future<void> initMap() async {
    await getUserLocation();
    await loadComplaints();

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> getUserLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final loc = LatLng(pos.latitude, pos.longitude);

      setState(() {
        userLocation = loc;
        selectedLocation ??= loc;
      });

      mapController.move(loc, 16);
    } catch (e) {
      debugPrint("GPS ERROR: $e");
    }
  }

  Future<void> loadComplaints() async {
    try {
      final data = await ApiService.getComplaints();

      setState(() {
        complaints = data;
      });
    } catch (e) {
      debugPrint("LOAD ERROR: $e");
    }
  }

  void onTapMap(TapPosition tapPosition, LatLng point) {
    setState(() {
      selectedLocation = point;
    });
  }

  void saveLocation() {
    if (selectedLocation == null) return;
    Navigator.pop(context, selectedLocation);
  }

  List<Marker> buildMarkers() {
    List<Marker> markers = [];

    if (userLocation != null) {
      markers.add(
        Marker(
          point: userLocation!,
          width: 40,
          height: 40,
          child: const Icon(
            Icons.person_pin_circle,
            color: Colors.blue,
            size: 40,
          ),
        ),
      );
    }

    if (selectedLocation != null) {
      markers.add(
        Marker(
          point: selectedLocation!,
          width: 40,
          height: 40,
          child: const Icon(
            Icons.location_pin,
            color: Colors.red,
            size: 40,
          ),
        ),
      );
    }

    for (var c in complaints) {
      final lat = double.tryParse(c['latitude']?.toString() ?? '');
      final lng = double.tryParse(c['longitude']?.toString() ?? '');

      if (lat == null || lng == null) continue;

      markers.add(
        Marker(
          point: LatLng(lat, lng),
          width: 40,
          height: 40,
          child: const Icon(
            Icons.location_on,
            color: Colors.orange,
            size: 40,
          ),
        ),
      );
    }

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    final center =
        selectedLocation ?? userLocation ?? const LatLng(15.4833, 120.5833);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Map"),
        backgroundColor: const Color(0xFF2F7F83),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: FlutterMap(
                    mapController: mapController,
                    options: MapOptions(
                      initialCenter: center,
                      initialZoom: 16,
                      onTap: onTapMap,
                    ),
                    children: [
                      // 🔥 FIXED TILE LAYER (MATCHING ADMIN SCREEN)
                      TileLayer(
                        urlTemplate:
                            "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                        userAgentPackageName: 'com.example.csociate',
                      ),

                      MarkerLayer(markers: buildMarkers()),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: getUserLocation,
                          icon: const Icon(Icons.my_location),
                          label: const Text("My Location"),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: saveLocation,
                          icon: const Icon(Icons.check),
                          label: const Text("Save"),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
