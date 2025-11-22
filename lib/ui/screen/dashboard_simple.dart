import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/service/SpeedDataService.dart';
import '../../core/state/AuthNotifier.dart';
import '../../shared/model/Incident.dart';
import 'package:geolocator/geolocator.dart';

class DashboardSimple extends StatefulWidget {
  const DashboardSimple({super.key});

  @override
  State<DashboardSimple> createState() => _DashboardSimpleState();
}

class _DashboardSimpleState extends State<DashboardSimple> {
  final SpeedDataService _svc = SpeedDataService();
  StreamSubscription? _speedSub;
  StreamSubscription? _posSub;
  StreamSubscription? _incidentSub;

  double _currentKph = 0.0;
  Position? _pos;
  Incident? _lastIncident;
  bool _gpsOk = false;
  bool _sensorsOk = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _svc.initialize();

    _speedSub = _svc.speedStream.listen((r) {
      setState(() {
        _currentKph = r.speedKph;
      });
    });

    _posSub = _svc.positionStream.listen((p) {
      setState(() {
        _pos = p;
      });
    });

    _incidentSub = _svc.incidentStream.listen((inc) {
      setState(() {
        _lastIncident = inc;
      });
      // TODO: escalate alert UI
    });
  }

  @override
  void dispose() {
    _speedSub?.cancel();
    _posSub?.cancel();
    _incidentSub?.cancel();
    _svc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthNotifier>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chronos Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (mounted) Navigator.of(context).pushReplacementNamed('/welcome');
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hello, ${auth.user ?? 'driver'}', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Current speed', style: TextStyle(fontSize: 14, color: Colors.grey)),
                        const SizedBox(height: 8),
                        Text('${_currentKph.toStringAsFixed(1)} km/h', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Position', style: TextStyle(fontSize: 14, color: Colors.grey)),
                        const SizedBox(height: 8),
                        Text(_pos != null ? '${_pos!.latitude.toStringAsFixed(5)}, ${_pos!.longitude.toStringAsFixed(5)}' : 'Unknown'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_lastIncident != null)
              Card(
                color: Colors.red.shade700,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Impact detected', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 8),
                      Text('At: ${_lastIncident!.timestamp.toLocal()}', style: const TextStyle(color: Colors.white70)),
                      Text('Speed: ${(_lastIncident!.speedMps * 3.6).toStringAsFixed(1)} km/h', style: const TextStyle(color: Colors.white70)),
                      Text('Acc mag: ${_lastIncident!.accMagnitude.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _svc.incidents.length,
                itemBuilder: (context, index) {
                  final inc = _svc.incidents[index];
                  return ListTile(
                    leading: const Icon(Icons.report, color: Colors.red),
                    title: Text('Incident ${inc.id}'),
                    subtitle: Text('${inc.timestamp.toLocal()} • ${(inc.speedMps*3.6).toStringAsFixed(1)} km/h'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
