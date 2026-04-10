import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller = Completer();

  LatLng _currentPosition = const LatLng(17.3850, 78.4867);
  final Set<Marker> _markers = {};

  LatLng? _selectedLocation;
  String _selectedAddress = "Tap on map to select location";

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  // 🔹 GET CURRENT LOCATION
  Future<void> _getLocation() async {
    LocationPermission permission = await Geolocator.requestPermission();

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    LatLng newPos = LatLng(position.latitude, position.longitude);

    setState(() {
      _currentPosition = newPos;

      _markers.add(
        Marker(
          markerId: const MarkerId("me"),
          position: newPos,
          infoWindow: const InfoWindow(title: "Your Location"),
        ),
      );
    });

    final controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newLatLngZoom(newPos, 15));
  }

  // 🔹 GET ADDRESS FROM LAT/LNG
  Future<void> _getAddress(LatLng position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark place = placemarks.first;

      setState(() {
        _selectedAddress =
            "${place.name}, ${place.street}, ${place.locality}, ${place.administrativeArea}";
      });
    } catch (e) {
      _selectedAddress = "Unable to fetch address";
    }
  }

  // 🔹 ADD MARKER
  void _addMarker(LatLng pos) {
    setState(() {
      _selectedLocation = pos;

      _markers.clear();
      _markers.add(
        Marker(
          markerId: const MarkerId("selected"),
          position: pos,
        ),
      );
    });

    _getAddress(pos);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Location")),

      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentPosition,
              zoom: 12,
            ),
            myLocationEnabled: true,
            markers: _markers,
            onTap: _addMarker,
            onMapCreated: (controller) {
              _controller.complete(controller);
            },
          ),

          // 🔥 ADDRESS BOX
          Positioned(
            bottom: 100,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _selectedAddress,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),

          // 🔥 CONFIRM BUTTON
          Positioned(
            bottom: 20,
            left: 16,
            right: 16,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.all(15),
              ),
              onPressed: () {
                if (_selectedLocation != null) {
                  Navigator.pop(context, _selectedAddress);
                }
              },
              child: const Text("Confirm Location"),
            ),
          ),
        ],
      ),
    );
  }
}