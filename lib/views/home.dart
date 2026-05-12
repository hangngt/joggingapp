import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:joggapp/core/color.dart';
import 'package:joggapp/data/database/Database.dart';
import 'package:joggapp/data/responsive/run_responsitory.dart';
import 'package:joggapp/data/services/auth_service.dart';
import 'package:joggapp/viewmodel/home_map.dart';
import 'package:joggapp/viewmodel/run_viewmodel.dart';
import 'package:joggapp/viewmodel/stats_viewmodel.dart';
import 'package:joggapp/views/loginscreen.dart';
import 'package:joggapp/views/run_screen.dart';
import 'package:joggapp/views/stats_screen.dart';
import 'package:joggapp/widgets/calendar.dart';
import 'package:joggapp/widgets/statitem.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();

    // tránh lỗi context
    Future.microtask(() {
      context.read<RunRepository>().loadRuns();
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<RunRepository>();
    final mapVM = context.watch<HomeMap>();

    //  Auto follow GPS
    if (mapVM.currentLocation != null) {
      _mapController.move(mapVM.currentLocation!, 16);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        title: FutureBuilder<String>(
          future: Database().getUsername(),
          builder: (context, snapshot) {
            final name = snapshot.data ?? "Guest";

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hello",
                  style: TextStyle(fontSize: 20, color: TColor.btncolor),
                ),
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: TColor.textprimary,
                  ),
                ),
              ],
            );
          },
        ),

        // LOGOUT
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () async {
              await context.read<AuthService>().logout();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 16),

              const SizedBox(height: 20),
              Calendar(),
              const SizedBox(height: 26),
              _summarydis(repo.todayDistance / 1000),
              const SizedBox(height: 20),
              _statsCard(
                repo.weeklyDistance / 1000,
                repo.weeklyDuration / 60,
                repo.weeklySteps.toDouble(),
                mapVM,
              ),

              const SizedBox(height: 20),

              // RECORD BUTTON
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffFF6B6B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () async {
                  final runVM = context.read<RunViewModel>();
                  runVM.start();

                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RunScreen()),
                  );
                },
                child: Text(
                  "Record",
                  // "Record",
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summarydis(double totaldis) {
    return Row(
      children: [
        Image.asset('images/home.jpg', height: 190),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            children: [
              const Text(
                "Today you run for",
                style: TextStyle(color: Colors.grey, fontSize: 20),
              ),
              const SizedBox(height: 4),
              Text(
                "${totaldis.toStringAsFixed(2)} km",
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff4C6EF5),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => ChangeNotifierProvider(
                            create: (_) => StatsViewModel(),
                            child: const StatsScreen(),
                          ),
                    ),
                  );
                },
                child: const Text('Details'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statsCard(double direct, double min, double streak, HomeMap vm) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TColor.calendaritem,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Statitem(
                icon: Icons.directions_run_outlined,
                value: "${direct.toStringAsFixed(2)} km",
              ),
              Statitem(
                icon: Icons.timer_outlined,
                value: "${min.toStringAsFixed(0)} min",
              ),
              Statitem(
                icon: Icons.local_fire_department_outlined,
                value: "${streak.toStringAsFixed(0)} steps",
              ),
            ],
          ),
          Expanded(child: Hero(tag: "mapHero", child: _buildmap(vm))),
        ],
      ),
    );
  }

  Widget _buildmap(HomeMap vm) {
    final location = vm.currentLocation ?? const LatLng(0, 0);

    return SizedBox(
      height: 180,
      width: 200,
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(initialCenter: location, initialZoom: 15),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.joggapp',
          ),

          // //  ROUTE
          // PolylineLayer(
          //   polylines:
          //       vm.route.isNotEmpty
          //           ? <Polyline<Object>>[
          //             Polyline<Object>(
          //               points: vm.route,
          //               strokeWidth: 4,
          //               color: Colors.blue,
          //             ),
          //           ]
          //           : <Polyline<Object>>[],
          // ),
          MarkerLayer(
            markers: [
              Marker(
                point: location,
                child: const Icon(Icons.location_pin, color: Colors.red),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
