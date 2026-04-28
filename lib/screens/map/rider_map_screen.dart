import 'dart:convert';
import 'dart:math';
import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/models/order_header.dart';
import 'package:eat_plus/models/user.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:eat_plus/utils/util_functions.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RiderMapScreen extends StatefulWidget {
  final OrderHeader orderHeader;
  final User user;
  final String? riderID;
  const RiderMapScreen({
    super.key,
    required this.orderHeader,
    required this.user,
    required this.riderID,
  });

  @override
  _RiderMapScreenState createState() => _RiderMapScreenState();
}

class _RiderMapScreenState extends State<RiderMapScreen> {
  late GoogleMapController mapController;
  final RiderService _riderService = RiderService();
  Timer? _timer;
  Timer? _fetchTimer;
  int riderID = 2;

  LatLng? _displayedRiderPosition; // marker position (moves every 5s)
  LatLng? _lastApiPosition; // previous API value
  LatLng? _nextApiPosition; // latest API value
  static const int _steps = 3; // 15s / 5s

  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  bool _isLoading = true;

  LatLng? _riderPosition;
  BitmapDescriptor? _riderIcon;
  List<LatLng> _routePoints = [];

  late LatLng _userPosition;
  LatLng? _currentRiderPosition; // This will be updated from API
  LatLng? _targetRiderPosition; // The next position to move towards
  int _interpolationStep = 0; // For smooth movement

  @override
  void initState() {
    super.initState();

    var latitude = double.parse(widget.user.lattitude ?? "0.0");
    var longitude = double.parse(widget.user.longitude ?? "0.0");
    _userPosition = LatLng(latitude, longitude);
    _initializeMapData();
    _startTracking();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fetchTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeMapData() async {
    setState(() {
      _isLoading = true;
    });

    await _fetchInitialRiderLocation();

    setState(() {
      _isLoading = false;
    });

    // await _loadPolyline();
    _updateMarkers();
  }

  Future<void> _fetchInitialRiderLocation() async {
    final data = await _riderService.getRiderLocation(
      widget.orderHeader.id.toString(),
      widget.riderID,
    );
    // setState(() {
    //   _currentRiderPosition = data.position;
    //   _targetRiderPosition = data.position;
    //   _updateMarkers();
    // });
    if(data == null ) { return;}
    setState(() {
      _displayedRiderPosition = data.position;
      _lastApiPosition = data.position;
      _nextApiPosition = data.position;
      _updateMarkers();
    });

    if (mapController != null) {
      _zoomToUserAndRider();
    }
  }

  Future<void> _loadPolyline() async {
    if (_currentRiderPosition == null) {
      debugPrintToConsole("Log: Rider position not yet available");
      return;
    }

    final List<LatLng> points = await _riderService.fetchRoutePoints(
      widget.orderHeader.id,
      _currentRiderPosition!,
      _userPosition,
    );
    // await _riderService.fetchRoutePoints(
    //   widget.orderHeader.id,
    //   _initialRiderPosition,
    //   _userPosition,
    // );

    if (points.isEmpty) {
      debugPrintToConsole("Log: Failed to fetch route points");
      return;
    }

    setState(() {
      _polylines.add(
        Polyline(
          polylineId: PolylineId(widget.orderHeader.id.toString()),
          points: points,
          color: Colors.blueAccent,
          width: 6,
          jointType: JointType.round,
        ),
      );
    });
    // setState(() {
    //   _routePoints = points;

    //   _polylines = {
    //     Polyline(
    //       polylineId: PolylineId(widget.orderHeader.id.toString()),
    //       points: _routePoints,
    //       color: Colors.blueAccent,
    //       width: 6,
    //       jointType: JointType.round,
    //     ),
    //   };
    // });
  }

  void _startTracking() {
    _fetchTimer = Timer.periodic(const Duration(seconds: 15), (timer) async {
      final data = await _riderService.getRiderLocation(
        widget.orderHeader.id.toString(),
        widget.riderID,
      );

      if(data == null ){ return; }
      if (mounted) {
        // setState(() {
        //   // _currentRiderPosition =  _riderPosition ?? _currentRiderPosition;
        //   _currentRiderPosition = data.position;
        //   _targetRiderPosition = data.position;
        //   _interpolationStep = 0;

        // });

        setState(() {
          _lastApiPosition = _displayedRiderPosition;
          _nextApiPosition = data.position;
          _interpolationStep = 0;
        });
      }
    });

    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      // if (_currentRiderPosition != null && _targetRiderPosition != null) {
      //   _interpolatePosition();
      // }
      _interpolatePosition();
    });
  }

  // void _interpolatePosition() {
  //   if (_currentRiderPosition == null || _targetRiderPosition == null) return;

  //   _interpolationStep++;
  //   if (_interpolationStep >= 6) {
  //     _interpolationStep = 0;
  //     return;
  //   }

  //   double fraction = _interpolationStep / 6.0;
  //   double lat = _currentRiderPosition!.latitude +
  //     (_targetRiderPosition!.latitude - _currentRiderPosition!.latitude) * fraction;
  //   double lng = _currentRiderPosition!.longitude +
  //     (_targetRiderPosition!.longitude - _currentRiderPosition!.longitude) * fraction;

  //   setState(() {
  //     _riderPosition = LatLng(lat, lng);
  //     _updateMarkers();
  //   });
  // }

  void _interpolatePosition() {
    if (_lastApiPosition == null || _nextApiPosition == null) return;
    if (_interpolationStep >= _steps) return;

    _interpolationStep++;

    final fraction = _interpolationStep / _steps;

    final lat =
        _lastApiPosition!.latitude +
        (_nextApiPosition!.latitude - _lastApiPosition!.latitude) * fraction;

    final lng =
        _lastApiPosition!.longitude +
        (_nextApiPosition!.longitude - _lastApiPosition!.longitude) * fraction;

    setState(() {
      _displayedRiderPosition = LatLng(lat, lng);
      _updateMarkers();
    });
  }

  double _degToRad(double deg) => deg * (3.141592653589793 / 180.0);

  double _haversineDistance(LatLng p1, LatLng p2) {
    const earthRadius = 6371000; // meters
    final dLat = _degToRad(p2.latitude - p1.latitude);
    final dLng = _degToRad(p2.longitude - p1.longitude);

    final a =
        (sin(dLat / 2) * sin(dLat / 2)) +
        cos(_degToRad(p1.latitude)) *
            cos(_degToRad(p2.latitude)) *
            (sin(dLng / 2) * sin(dLng / 2));

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  int _findClosestPolylineIndex(LatLng riderPos, List<LatLng> polyline) {
    double minDistance = double.infinity;
    int closestIndex = 0;

    for (int i = 0; i < polyline.length; i++) {
      final dist = _haversineDistance(riderPos, polyline[i]);
      if (dist < minDistance) {
        minDistance = dist;
        closestIndex = i;
      }
    }
    return closestIndex;
  }

  double _distanceToPolyline(LatLng riderPos, List<LatLng> polyline) {
    double minDistance = double.infinity;
    for (final p in polyline) {
      final d = _haversineDistance(riderPos, p);
      if (d < minDistance) minDistance = d;
    }
    return minDistance;
  }

  Future<void> _updatePolylineWithRider(LatLng riderPos) async {
    if (_routePoints.isEmpty) return;

    final deviation = _distanceToPolyline(riderPos, _routePoints);

    // 40 meters deviation threshold
    if (deviation > 40) {
      // Re-fetch polyline from CURRENT rider position
      final newPoints = await _riderService.fetchRoutePoints(
        widget.orderHeader.id,
        riderPos,
        _userPosition,
      );

      if (newPoints.isNotEmpty) {
        setState(() {
          _routePoints = newPoints;
          _polylines = {
            Polyline(
              polylineId: PolylineId(widget.orderHeader.id.toString()),
              points: _routePoints,
              color: Colors.blueAccent,
              width: 6,
            ),
          };
        });
      }
      return;
    }

    // Trim polyline
    final closestIndex = _findClosestPolylineIndex(riderPos, _routePoints);

    if (closestIndex > 0 && closestIndex < _routePoints.length) {
      setState(() {
        _routePoints = _routePoints.sublist(closestIndex);
        _polylines = {
          Polyline(
            polylineId: PolylineId(widget.orderHeader.id.toString()),
            points: _routePoints,
            color: Colors.blueAccent,
            width: 6,
          ),
        };
      });
    }
  }

  void _updateMarkers() {
    final Set<Marker> newMarkers = {};

    // User Marker
    newMarkers.add(
      Marker(
        markerId: const MarkerId('user_location'),
        position: _userPosition,
        infoWindow: InfoWindow(title: context.l10n.yourLocation),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
    );

    // Rider Marker
    // if (_riderPosition != null || _currentRiderPosition  != null) {
    //   newMarkers.add(
    //     Marker(
    //       markerId: const MarkerId('rider_location'),
    //       position: _riderPosition ?? _currentRiderPosition ?? _userPosition,
    //       infoWindow: const InfoWindow(title: 'Rider is on the way'),
    //       icon:BitmapDescriptor.defaultMarkerWithHue(
    //         BitmapDescriptor.hueOrange,
    //       ),
    //     ),
    //   );
    // }
    if (_displayedRiderPosition != null) {
      newMarkers.add(
        Marker(
          markerId: const MarkerId('rider_location'),
          position: _displayedRiderPosition!,
          infoWindow: InfoWindow(title: context.l10n.riderOnTheWay),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange,
          ),
        ),
      );
    }

    setState(() {
      _markers = newMarkers;
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void _zoomToUserAndRider() {
    final rider = _displayedRiderPosition;
    if (rider == null) return;

    final user = _userPosition;

    final bounds = LatLngBounds(
      southwest: LatLng(
        min(user.latitude, rider.latitude),
        min(user.longitude, rider.longitude),
      ),
      northeast: LatLng(
        max(user.latitude, rider.latitude),
        max(user.longitude, rider.longitude),
      ),
    );

    mapController.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "${context.l10n.riderScreenHeader}  #${widget.orderHeader.id}",
        ),
      ),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _userPosition,
              zoom: 15.0,
            ),
            markers: _markers,
            // polylines: _polylines,
            polylines: const {},
            myLocationEnabled: false,
            zoomControlsEnabled: false,
          ),

          if (_isLoading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}

class RiderLocationData {
  final LatLng position;
  final DateTime timestamp;
  RiderLocationData(this.position, this.timestamp);
}

class RiderService {
  final PolylinePoints _polylinePoints = PolylinePoints(
    apiKey: "dfgsdfgsdfgsdfg-hgyc", //they key i will delete
  );

  Future<RiderLocationData?> getRiderLocation(
    String orderId,
    String? riderID,
  ) async {
    try {
      final ApiService apiService = ApiService();
      return await apiService.getRiderLocation(orderId, riderID);
    } catch (e) {
      debugPrintToConsole('Error fetching rider location: $e');
      return null;
    }
  }

  Future<List<LatLng>> fetchRoutePoints(
    int? orderId,
    LatLng origin,
    LatLng destination,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'route_polyline_$orderId';

    final cached = prefs.getString(cacheKey);
    if (cached != null && cached.isNotEmpty) {
      final List list = jsonDecode(cached);
      debugPrintToConsole("using from cache $list");
      return list.map((e) => LatLng(e[0], e[1])).toList();
    }

    final PolylineResult result = await _polylinePoints
        .getRouteBetweenCoordinates(
          request: PolylineRequest(
            origin: PointLatLng(origin.latitude, origin.longitude),
            destination: PointLatLng(
              destination.latitude,
              destination.longitude,
            ),
            mode: TravelMode.driving,
          ),
        );

    if (result.points.isEmpty) {
      debugPrintToConsole("Log: No route returned from Directions API");
      return [];
    }

    final encodedJson = jsonEncode(
      result.points.map((p) => [p.latitude, p.longitude]).toList(),
    );

    await prefs.setString(cacheKey, encodedJson);
    debugPrintToConsole("calling routes and storing to cache ");
    return result.points.map((p) => LatLng(p.latitude, p.longitude)).toList();
  }
}
