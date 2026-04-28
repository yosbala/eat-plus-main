import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/models/user.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationPickerScreen extends StatefulWidget {
  final User? user;
  final ApiService apiService;

  const LocationPickerScreen({
    super.key,
    required this.user,
    required this.apiService,
  });

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  late GoogleMapController _mapController;

  LatLng _selectedLatLng = const LatLng(37.42796133580664, -122.085749655962);
  bool _checkingOrder = true;

  bool _loadingAddress = false;
  bool _locationReady = false;

  @override
  void initState() {
    super.initState();
    _validateOrderStatus();
    _initUserLocation();
  }

  Future<void> _initUserLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return;
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    final userLatLng = LatLng(position.latitude, position.longitude);

    setState(() {
      _selectedLatLng = userLatLng;
      _locationReady = true;
    });

    _mapController.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: userLatLng, zoom: 16),
      ),
    );
  }

  Future<void> _validateOrderStatus() async {
    if (widget.user == null) {
      Navigator.pop(context);
      return;
    }

    final result = await widget.apiService.getCurrentOrderByCustomerId(
      widget.user!.personId,
    );

    final salesID = result?['SalesId'];

    if (salesID != 0) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.cannotPlaceOrderMsg)));

      Navigator.pop(context);
      return;
    }

    setState(() => _checkingOrder = false);
    _initUserLocation();
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;

    if (_locationReady) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: _selectedLatLng, zoom: 16),
        ),
      );
    }
  }

  void _onCameraMove(CameraPosition position) {
    _selectedLatLng = position.target;
  }

  Future<String> _getAddressFromLatLng(LatLng latLng) async {
    final placemarks = await placemarkFromCoordinates(
      latLng.latitude,
      latLng.longitude,
    );

    if (placemarks.isEmpty) return context.l10n.unknownLocation;

    final place = placemarks.first;

    return [
      place.street,
      place.subLocality,
      place.locality,
      place.administrativeArea,
      place.country,
    ].where((e) => e != null && e!.isNotEmpty).join(', ');
  }

  Future<void> _confirmLocation() async {
    setState(() => _loadingAddress = true);

    try {
      final address = await _getAddressFromLatLng(_selectedLatLng);

      final pickedData = PickedData(latLong: _selectedLatLng, address: address);

      Navigator.pop(context, pickedData);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar( SnackBar(content: Text(context.l10n.failedToGetAddress)));
    } finally {
      setState(() => _loadingAddress = false);
    }
  }

  Future<void> _goToMyLocation() async {
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    final latLng = LatLng(position.latitude, position.longitude);

    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(CameraPosition(target: latLng, zoom: 16)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text(context.l10n.pickLocation),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _checkingOrder
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                GoogleMap(
                  onMapCreated: _onMapCreated,
                  initialCameraPosition: CameraPosition(
                    target: _selectedLatLng,
                    zoom: 16,
                  ),
                  onCameraMove: _onCameraMove,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                ),

                // Center marker
                const Center(
                  child: Icon(Icons.location_on, size: 50, color: Colors.red),
                ),

                Positioned(
                  right: 16,
                  bottom: 110,
                  child: FloatingActionButton(
                    onPressed: _goToMyLocation,
                    child: const Icon(Icons.my_location),
                  ),
                ),

                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: ElevatedButton(
                    onPressed: _loadingAddress ? null : _confirmLocation,
                    child: _loadingAddress
                        ? const CircularProgressIndicator()
                        :  Text(context.l10n.selectThisLocation),
                  ),
                ),
              ],
            ),
    );
  }
}

class PickedData {
  final LatLng latLong;
  final String address;

  PickedData({required this.latLong, required this.address});
}
