import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:joggapp/viewmodel/home_map.dart';
import 'package:joggapp/viewmodel/stats_viewmodel.dart';
import 'package:latlong2/latlong.dart';
import 'package:joggapp/viewmodel/run_viewmodel.dart';
import 'package:provider/provider.dart';

class RunScreen extends StatefulWidget {
  const RunScreen({super.key});

  @override
  State<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends State<RunScreen> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<RunViewModel>(
        builder: (context, vm, _) {
          final location =
              vm.currentLocation != null
                  ? LatLng(
                    vm.currentLocation!.latitude,
                    vm.currentLocation!.longitude,
                  )
                  : const LatLng(16.07, 108.22);

          ///  AUTO FOLLOW GPS
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (vm.currentLocation != null) {
              _mapController.move(location, 17);
            }
          });

          return Hero(
            tag: "mapHero",
            child: Stack(
              children: [
                ///  MAP
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(initialCenter: location, initialZoom: 16),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.joggapp',
                    ),

                    /// ROUTE
                    PolylineLayer(
                      polylines:
                          vm.route.isNotEmpty
                              ? <Polyline>[
                                Polyline(
                                  points:
                                      vm.route
                                          .map(
                                            (e) =>
                                                LatLng(e.latitude, e.longitude),
                                          )
                                          .toList(),
                                  strokeWidth: 4,
                                  color: Colors.blue,
                                ),
                              ]
                              : <Polyline>[],
                    ),

                    ///  CURRENT LOCATION
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: location,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.blue.withOpacity(0.3),
                            ),
                            child: const Icon(
                              Icons.circle,
                              color: Colors.blue,
                              size: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                /// UI PANEL
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildBottomPanel(vm),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomPanel(RunViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Steps", style: TextStyle(color: Colors.white)),

          const SizedBox(height: 10),

          /// Step
          Text(
            "${vm.steps}",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          /// TIME + DISTANCE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text("Time\n${vm.time}", style: TextStyle(color: Colors.white)),
              Text(
                "Distance\n${(vm.distance / 1000).toStringAsFixed(2)} km",
                style: TextStyle(color: Colors.white),
              ),
              Text("Steps\n${vm.steps}", style: TextStyle(color: Colors.white)),
            ],
          ),

          const SizedBox(height: 20),

          ///  START / PAUSE
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: () {
              if (!vm.isRecording) {
                vm.start();
              } else if (vm.isPaused) {
                vm.resume();
              } else {
                vm.pause();
              }
            },
            child: Text(
              !vm.isRecording
                  ? "Start"
                  : vm.isPaused
                  ? "Resume"
                  : "Pause",
            ),
          ),

          const SizedBox(height: 10),

          /// STOP
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: () async {
              print("STOP CLICKED");

              try {
                await vm.stop(context).timeout(const Duration(seconds: 5));
              } catch (e) {
                print("Stop timeout or error: $e");
              }

              context.read<HomeMap>().init();

              Navigator.pop(context);
            },
            child: const Text("Stop"),
          ),
        ],
      ),
    );
  }
}
