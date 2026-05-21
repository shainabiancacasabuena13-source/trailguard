import 'package:flutter/material.dart';
import '../models/trail_data.dart';
import '../services/location_service.dart';
import 'emergency_service.dart';
import '../utils/constants.dart';

class EmergencyPage extends StatefulWidget {
  const EmergencyPage({super.key});

  @override
  State<EmergencyPage> createState() => _EmergencyPageState();
}

class _EmergencyPageState extends State<EmergencyPage> {
  final EmergencyService _emergencyService = EmergencyService();
  final LocationService _locationService = LocationService();
  TrailData? _currentTrail;

  @override
  void initState() {
    super.initState();
    _loadTrailData();
  }

  void _loadTrailData() {
    setState(() {
      _currentTrail = _locationService.getSampleTrail();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Emergency"),
        backgroundColor: AppConstants.emergencyColor,
      ),
      body: _currentTrail == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.warning_amber, color: AppConstants.emergencyColor, size: 80),
                  const SizedBox(height: 20),
                  const Text(
                    "EMERGENCY ASSISTANCE",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppConstants.emergencyColor),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.emergencyColor,
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    ),
                    icon: const Icon(Icons.phone, size: 24),
                    label: const Text("CALL EMERGENCY", style: TextStyle(fontSize: 16)),
                    onPressed: () => _emergencyService.callEmergency(),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[800],
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    ),
                    icon: const Icon(Icons.message, size: 24),
                    label: const Text("SEND SOS SMS", style: TextStyle(fontSize: 16)),
                    onPressed: () => _emergencyService.sendEmergencySMS(_currentTrail!),
                  ),
                ],
              ),
            ),
    );
  }
}