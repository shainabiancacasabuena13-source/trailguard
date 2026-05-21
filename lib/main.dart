import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TrailGuard',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const MapScreen(),
    const StartHikeScreen(),
    const HistoryScreen(),
    const SettingsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.green[700],
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Map'),
          BottomNavigationBarItem(icon: Icon(Icons.hiking), label: 'Start Hike'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

// ==============================================
// 🟢 HOME SCREEN
// ==============================================
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TrailGuard - Home'),
        backgroundColor: Colors.green[700],
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hiking, size: 100, color: Colors.green),
            const SizedBox(height: 20),
            Text(
              'Welcome to TrailGuard!',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Your safe companion for hiking & trail navigation in Central Visayas',
              style: TextStyle(fontSize: 16, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ListTile(leading: Icon(Icons.location_on, color: Colors.green), title: Text('Cebu, Bohol & Negros Maps')),
                    ListTile(leading: Icon(Icons.gps_fixed, color: Colors.green), title: Text('Real-time Location Tracking')),
                    ListTile(leading: Icon(Icons.shield, color: Colors.green), title: Text('Safety & Trail Info')),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==============================================
// 🗺️ MAP SCREEN
// ==============================================
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final LatLng _center = const LatLng(10.3157, 123.9005); // Cebu
  // final LatLng _center = const LatLng(9.8417, 124.1923); // Bohol
  // final LatLng _center = const LatLng(10.0500, 123.0170); // Negros

  final MapController _mapController = MapController();
  LatLng? _userLocation;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Map View'), backgroundColor: Colors.green[700]),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 9.0,
              minZoom: 5.0,
              maxZoom: 18.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.trailguard',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _center,
                    width: 50,
                    height: 50,
                    child: const Icon(Icons.location_city, color: Colors.red, size: 45),
                  ),
                  if (_userLocation != null)
                    Marker(
                      point: _userLocation!,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.my_location, color: Colors.blue, size: 40),
                    ),
                ],
              ),
            ],
          ),

          // Zoom Buttons
          Positioned(
            left: 10,
            top: MediaQuery.of(context).size.height / 2 - 50,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: "zoomIn",
                  mini: true,
                  backgroundColor: Colors.white,
                  onPressed: () => _mapController.move(_mapController.camera.center, _mapController.camera.zoom + 1),
                  child: const Icon(Icons.add, color: Colors.black),
                ),
                const SizedBox(height: 5),
                FloatingActionButton(
                  heroTag: "zoomOut",
                  mini: true,
                  backgroundColor: Colors.white,
                  onPressed: () => _mapController.move(_mapController.camera.center, _mapController.camera.zoom - 1),
                  child: const Icon(Icons.remove, color: Colors.black),
                ),
              ],
            ),
          ),

          // My Location Button
          Positioned(
            right: 15,
            bottom: 30,
            child: FloatingActionButton(
              heroTag: "loc",
              backgroundColor: Colors.green[700],
              onPressed: _getMyLocation,
              child: const Icon(Icons.my_location, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _getMyLocation() async {
    if (!mounted) return;
    bool enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      _showMsg("Turn on GPS");
      return;
    }

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm != LocationPermission.whileInUse && perm != LocationPermission.always) {
      _showMsg("Permission denied");
      return;
    }

    Position pos = await Geolocator.getCurrentPosition();
    setState(() {
      _userLocation = LatLng(pos.latitude, pos.longitude);
    });
    _mapController.move(_userLocation!, 15);
  }

  void _showMsg(String txt) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(txt)));
  }
}

// ==============================================
// ⛰️ START HIKE SCREEN
// ==============================================
class StartHikeScreen extends StatefulWidget {
  const StartHikeScreen({super.key});

  @override
  State<StartHikeScreen> createState() => _StartHikeScreenState();
}

class _StartHikeScreenState extends State<StartHikeScreen> {
  bool _isHiking = false;
  String _status = "Not Started";
  LatLng? _currentLoc;

  Future<void> _startHike() async {
    bool enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      _show("Enable GPS first");
      return;
    }

    Position pos = await Geolocator.getCurrentPosition();
    setState(() {
      _isHiking = true;
      _status = "Hiking in progress...";
      _currentLoc = LatLng(pos.latitude, pos.longitude);
    });
    _show("Hike started! Location tracking ON");
  }

  void _stopHike() {
    setState(() {
      _isHiking = false;
      _status = "Hike ended. Saved to History.";
    });
    _show("Hike finished! Record saved.");
  }

  void _show(String txt) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(txt)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Start Hike'), backgroundColor: Colors.green[700]),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.hiking, size: 100, color: _isHiking ? Colors.green : Colors.grey),
              const SizedBox(height: 20),
              Text("Status: $_status", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              if (_currentLoc != null)
                Text("Location: ${_currentLoc!.latitude.toStringAsFixed(4)}, ${_currentLoc!.longitude.toStringAsFixed(4)}"),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: Icon(_isHiking ? Icons.stop : Icons.play_arrow),
                  label: Text(_isHiking ? "STOP HIKE" : "START HIKE"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isHiking ? Colors.red : Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  onPressed: _isHiking ? _stopHike : _startHike,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==============================================
// 📜 HISTORY SCREEN
// ==============================================
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  final List<Map<String, String>> _hikes = const [
    {"trail": "Osmeña Peak", "date": "May 18, 2026", "duration": "3h 15m", "distance": "5.2 km"},
    {"trail": "Kawasan Falls Trail", "date": "May 10, 2026", "duration": "2h 40m", "distance": "3.8 km"},
    {"trail": "Chocolate Hills Trail", "date": "May 2, 2026", "duration": "4h 05m", "distance": "7.1 km"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hike History'), backgroundColor: Colors.green[700]),
      body: _hikes.isEmpty
          ? const Center(child: Text("No hike history yet.", style: TextStyle(fontSize: 16, color: Colors.grey)))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _hikes.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (ctx, i) {
                final h = _hikes[i];
                return Card(
                  elevation: 2,
                  child: ListTile(
                    leading: const Icon(Icons.history, color: Colors.green, size: 40),
                    title: Text(h["trail"]!, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("Date: ${h["date"]}\nDuration: ${h["duration"]} | Distance: ${h["distance"]}"),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}

// ==============================================
// ⚙️ SETTINGS SCREEN
// ==============================================
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _gpsEnabled = true;
  bool _notificationsOn = true;
  String _mapType = "OpenStreetMap";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), backgroundColor: Colors.green[700]),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text("Enable GPS / Location"),
            subtitle: const Text("Allow app to track your location"),
            value: _gpsEnabled,
            activeColor: Colors.green,
            onChanged: (v) => setState(() => _gpsEnabled = v),
          ),
          const Divider(),

          SwitchListTile(
            title: const Text("Enable Notifications"),
            subtitle: const Text("Alerts for safety & trail updates"),
            value: _notificationsOn,
            activeColor: Colors.green,
            onChanged: (v) => setState(() => _notificationsOn = v),
          ),
          const Divider(),

          ListTile(
            title: const Text("Map Provider"),
            subtitle: Text("Current: $_mapType"),
            trailing: DropdownButton<String>(
              value: _mapType,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(value: "OpenStreetMap", child: Text("OpenStreetMap")),
                DropdownMenuItem(value: "Satellite", child: Text("Satellite")),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _mapType = val);
              },
            ),
          ),
          const Divider(),

          ListTile(
            title: const Text("About TrailGuard"),
            subtitle: const Text("Version 1.0.0 | Central Visayas Edition"),
            leading: const Icon(Icons.info_outline, color: Colors.blueGrey),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: "TrailGuard",
                applicationVersion: "1.0.0",
                applicationLegalese: "© 2026 Central Visayas Trail Navigation",
              );
            },
          ),
        ],
      ),
    );
  }
}