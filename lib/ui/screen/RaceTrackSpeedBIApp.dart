import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/state/AuthNotifier.dart';
import '../../core/service/SpeedDataService.dart';
import 'package:geolocator/geolocator.dart';
import '../../shared/model/Incident.dart';
import 'welcome_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'dashboard_simple.dart';

class RaceTrackSpeedBIApp extends StatelessWidget {
  const RaceTrackSpeedBIApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthNotifier()),
        Provider(create: (_) => SpeedDataService()),
      ],
      child: MaterialApp(
        title: 'Chronos',
        debugShowCheckedModeBanner: false,
        theme: _buildModernRacingTheme(),
        initialRoute: '/',
        routes: {
          '/': (ctx) => const _StartupRouter(),
          '/welcome': (ctx) => const WelcomeScreen(),
          '/login': (ctx) => const LoginScreen(),
          '/register': (ctx) => const RegisterScreen(),
          // Route wired to a fun dashboard that displays profile + data
          '/dashboard': (ctx) => const FunDashboard(),
        },
      ),
    );
  }


  ThemeData _buildModernRacingTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      // Modern Color Scheme inspired by racing/automotive themes
      colorScheme: const ColorScheme.dark(
        // Primary: Racing Red with gradient feel
        primary: Color(0xFFFF3B30),
        primaryContainer: Color(0xFF2A0A0A),
        onPrimary: Colors.white,
        onPrimaryContainer: Color(0xFFFFB3B3),

        // Secondary: Electric Blue for speed/technology
        secondary: Color(0xFF007AFF),
        secondaryContainer: Color(0xFF0A1A2A),
        onSecondary: Colors.white,
        onSecondaryContainer: Color(0xFFB3D9FF),

        // Tertiary: Neon Green for acceleration/performance
        tertiary: Color(0xFF30D158),
        tertiaryContainer: Color(0xFF0A2A0A),
        onTertiary: Colors.black,
        onTertiaryContainer: Color(0xFFB3FFB3),

        // Background: Deep automotive blacks
        surface: Color(0xFF111318),
        // Slightly warmer than pure black
        surfaceContainerLowest: Color(0xFF0A0C0F),
        surfaceContainerLow: Color(0xFF191C21),
        surfaceContainer: Color(0xFF1D2026),
        surfaceContainerHigh: Color(0xFF272A30),
        surfaceContainerHighest: Color(0xFF32353B),

        onSurface: Color(0xFFE5E5E7),
        onSurfaceVariant: Color(0xFFBDBDBD),

        // Error: Bright warning red
        error: Color(0xFFFF453A),
        onError: Colors.white,
        errorContainer: Color(0xFF2A0A0A),
        onErrorContainer: Color(0xFFFFB3B3),

        // Outline colors for borders and dividers
        outline: Color(0xFF48484A),
        outlineVariant: Color(0xFF2C2C2E),

        // Inverse colors
        inverseSurface: Color(0xFFE5E5E7),
        onInverseSurface: Color(0xFF111318),
        inversePrimary: Color(0xFFCC0000),
      ),

      // Background colors
      scaffoldBackgroundColor: const Color(0xFF0A0C0F),
      canvasColor: const Color(0xFF111318),
      cardColor: const Color(0xFF1D2026),
      dividerColor: const Color(0xFF48484A),

      // Typography with modern racing feel
      fontFamily: 'SF Pro Display',
      // Fallback to system font if not available
      textTheme: const TextTheme(
        // Display styles - for large hero text
        displayLarge: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 57,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.25,
          height: 1.12,
        ),
        displayMedium: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 45,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
          height: 1.16,
        ),
        displaySmall: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 36,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
          height: 1.22,
        ),

        // Headline styles - for section headers
        headlineLarge: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 32,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
          height: 1.25,
        ),
        headlineMedium: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          height: 1.29,
        ),
        headlineSmall: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 24,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          height: 1.33,
        ),

        // Title styles - for card titles
        titleLarge: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          height: 1.27,
        ),
        titleMedium: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
          height: 1.50,
        ),
        titleSmall: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          height: 1.43,
        ),

        // Body styles - for content
        bodyLarge: TextStyle(
          color: Color(0xFFBDBDBD),
          fontSize: 16,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.5,
          height: 1.50,
        ),
        bodyMedium: TextStyle(
          color: Color(0xFFBDBDBD),
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.25,
          height: 1.43,
        ),
        bodySmall: TextStyle(
          color: Color(0xFF8E8E93),
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.4,
          height: 1.33,
        ),

        // Label styles - for buttons and small text
        labelLarge: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          height: 1.43,
        ),
        labelMedium: TextStyle(
          color: Color(0xFFBDBDBD),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          height: 1.33,
        ),
        labelSmall: TextStyle(
          color: Color(0xFF8E8E93),
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          height: 1.45,
        ),
      ),

      // AppBar theme
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF111318),
        foregroundColor: Color(0xFFE5E5E7),
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Color(0xFF1D2026),
        titleTextStyle: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: Color(0xFF0A0C0F),
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      ),
      // Elevated button theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF3B30),
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: const Color(0xFFFF3B30).withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),

      // Floating action button theme
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFFFF3B30),
        foregroundColor: Colors.white,
        elevation: 6,
        shape: CircleBorder(),
      ),

      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1D2026),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF48484A), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF48484A), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF007AFF), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF453A), width: 1),
        ),
        labelStyle: const TextStyle(color: Color(0xFFBDBDBD), fontSize: 16),
        hintStyle: const TextStyle(color: Color(0xFF8E8E93), fontSize: 16),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),

      // Bottom navigation bar theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF111318),
        selectedItemColor: Color(0xFFFF3B30),
        unselectedItemColor: Color(0xFF8E8E93),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),

      // Switch theme
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return const Color(0xFF8E8E93);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF30D158);
          }
          return const Color(0xFF48484A);
        }),
      ),

      // Slider theme
      sliderTheme: const SliderThemeData(
        activeTrackColor: Color(0xFFFF3B30),
        inactiveTrackColor: Color(0xFF48484A),
        thumbColor: Colors.white,
        overlayColor: Color(0x1FFF3B30),
        valueIndicatorColor: Color(0xFFFF3B30),
        valueIndicatorTextStyle: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

}

// A playful, colorful dashboard that displays profile info and sample data
class FunDashboard extends StatefulWidget {
  const FunDashboard({super.key});

  @override
  State<FunDashboard> createState() => _FunDashboardState();
}

class _FunDashboardState extends State<FunDashboard> {
  double _speedKph = 0.0;
  Position? _position;
  Incident? _lastIncident;
  bool _gpsOnline = false;
  bool _sensorsOnline = false;

  StreamSubscription? _speedSub;
  StreamSubscription? _posSub;
  StreamSubscription? _incSub;
  StreamSubscription? _gpsSub;
  StreamSubscription? _sensorsSub;

  @override
  void initState() {
    super.initState();
    // Initialize SpeedDataService and subscribe to streams
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final svc = Provider.of<SpeedDataService>(context, listen: false);
      svc.initialize();

      _speedSub = svc.speedStream.listen((r) {
        setState(() {
          _speedKph = r.speedKph;
        });
      });

      _posSub = svc.positionStream.listen((p) {
        setState(() {
          _position = p;
        });
      });

      _incSub = svc.incidentStream.listen((inc) {
        setState(() {
          _lastIncident = inc;
        });
        // show alert
        if (mounted) {
          final msg = 'Impact detected • ${inc.timestamp.toLocal()}';
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
        }
      });

      _gpsSub = svc.gpsStatusStream.listen((v) {
        setState(() { _gpsOnline = v; });
      });

      _sensorsSub = svc.sensorsStatusStream.listen((v) {
        setState(() { _sensorsOnline = v; });
      });
    });
  }

  @override
  void dispose() {
    _speedSub?.cancel();
    _posSub?.cancel();
    _incSub?.cancel();
    _gpsSub?.cancel();
    _sensorsSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final auth = Provider.of<AuthNotifier>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chronos — Live Dashboard'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_outlined),
            onPressed: () async {
              // Stop sensors and clear session
              final svc = Provider.of<SpeedDataService>(context, listen: false);
              await svc.dispose();
              final a = Provider.of<AuthNotifier>(context, listen: false);
              await a.logout();
              if (mounted) Navigator.of(context).pushReplacementNamed('/welcome');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Live speed card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Current Speed', style: text.titleMedium),
                          const SizedBox(height: 8),
                          Text('${_speedKph.toStringAsFixed(1)} km/h', style: text.displaySmall?.copyWith(fontSize: 36, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Row(children: [
                            _StatusDot(label: 'GPS', ok: _gpsOnline),
                            const SizedBox(width: 8),
                            _StatusDot(label: 'Sensors', ok: _sensorsOnline),
                          ])
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Icon(Icons.speed, size: 44, color: theme.colorScheme.primary),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.map), label: const Text('Locate'))
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Profile header
              _buildProfileHeader(context),
              const SizedBox(height: 20),

              // Card list (events / sessions)
              Text('Recent Sessions', style: text.headlineSmall),
              const SizedBox(height: 12),
              SizedBox(
                height: 160,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: const [
                    _EventCard(title: 'Summer Circuit', subtitle: 'San Francisco', tag: '24 Sep', gradientA: Color(0xFF7C3AED), gradientB: Color(0xFF06B6D4)),
                    SizedBox(width: 12),
                    _EventCard(title: 'Night Drift', subtitle: 'Monaco', tag: '12 Oct', gradientA: Color(0xFFFB7185), gradientB: Color(0xFFFFD54F)),
                    SizedBox(width: 12),
                    _EventCard(title: 'Speed Trials', subtitle: 'Silverstone', tag: '05 Nov', gradientA: Color(0xFF10B981), gradientB: Color(0xFF3B82F6)),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              Text('Insights', style: text.headlineSmall),
              const SizedBox(height: 12),
              _InsightTile(title: 'Weekly Distance', subtitle: '342 km', icon: Icons.timeline, color: theme.colorScheme.secondary),
              const SizedBox(height: 8),
              _InsightTile(title: 'Best Lap', subtitle: '1:32.45', icon: Icons.speed, color: theme.colorScheme.primary),

              const SizedBox(height: 36),

              // Last incident
              if (_lastIncident != null) ...[
                Text('Last Incident', style: text.headlineSmall),
                const SizedBox(height: 8),
                Card(
                  color: Colors.red.shade900,
                  child: ListTile(
                    title: Text('Impact • ${_lastIncident!.timestamp.toLocal()}'),
                    subtitle: Text('Speed: ${( _lastIncident!.speedMps * 3.6).toStringAsFixed(1)} km/h • AccMag: ${_lastIncident!.accMagnitude.toStringAsFixed(2)}'),
                    trailing: IconButton(icon: const Icon(Icons.open_in_new), onPressed: () {}),
                  ),
                ),
              ],

              const SizedBox(height: 18),

              // GPS position
              Text('Position', style: text.titleMedium),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_position != null ? '${_position!.latitude.toStringAsFixed(5)}, ${_position!.longitude.toStringAsFixed(5)}' : 'No fix', style: text.bodyMedium),
                    Text(_position != null ? 'Alt ${_position!.altitude.toStringAsFixed(1)} m' : '', style: text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    final theme = Theme.of(context);
    final auth = Provider.of<AuthNotifier>(context);
    final username = auth.user ?? 'Guest';
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF111827), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Avatar with ring
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [Color(0xFFFFD54F), Color(0xFFFB7185)]),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 6, offset: const Offset(0,4))],
            ),
            child: CircleAvatar(
              radius: 34,
              backgroundImage: const NetworkImage('https://picsum.photos/200'),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(username, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 16, color: Colors.white70),
                    const SizedBox(width: 6),
                    Text(_position != null ? '${_position!.latitude.toStringAsFixed(3)}, ${_position!.longitude.toStringAsFixed(3)}' : 'No GPS fix', style: theme.textTheme.bodyMedium),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.person_add_alt_1, size: 16),
                      label: const Text('Follow'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text('Message'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        side: BorderSide(color: theme.dividerColor),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Logout small button inside header for convenience
                    OutlinedButton.icon(
                      onPressed: () async {
                        final svc = Provider.of<SpeedDataService>(context, listen: false);
                        await svc.dispose();
                        final a = Provider.of<AuthNotifier>(context, listen: false);
                        await a.logout();
                        if (mounted) Navigator.of(context).pushReplacementNamed('/welcome');
                      },
                      icon: const Icon(Icons.logout, size: 16),
                      label: const Text('Logout'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        side: BorderSide(color: theme.dividerColor),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color colorA;
  final Color colorB;
  const _StatCard({required this.title, required this.value, required this.colorA, required this.colorB});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [colorA, colorB]),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: colorA.withOpacity(0.25), blurRadius: 12, offset: const Offset(0,6))],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String tag;
  final Color gradientA;
  final Color gradientB;
  const _EventCard({required this.title, required this.subtitle, required this.tag, required this.gradientA, required this.gradientB});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(colors: [gradientA, gradientB]),
        boxShadow: [BoxShadow(color: gradientA.withOpacity(0.25), blurRadius: 12, offset: const Offset(0,6))],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(tag, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
              CircleAvatar(radius: 14, backgroundColor: Colors.white24, child: const Icon(Icons.bookmark_outline, color: Colors.white, size: 16)),
            ],
          ),
          const Spacer(),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  const _InsightTile({required this.title, required this.subtitle, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: CircleAvatar(backgroundColor: color.withOpacity(0.2), child: Icon(icon, color: color)),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {},
    );
  }
}

class _StatusDot extends StatelessWidget {
  final String label;
  final bool ok;
  const _StatusDot({required this.label, required this.ok});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: ok ? Colors.greenAccent : Colors.redAccent,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: (ok ? Colors.greenAccent : Colors.redAccent).withOpacity(0.3), blurRadius: 6, offset: const Offset(0,2))],
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _StartupRouter extends StatefulWidget {
  const _StartupRouter();

  @override
  State<_StartupRouter> createState() => _StartupRouterState();
}

class _StartupRouterState extends State<_StartupRouter> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final auth = Provider.of<AuthNotifier>(context, listen: false);
    await auth.restore();
    if (!mounted) return;
    setState(() { _loading = false; });
    if (auth.isAuthenticated) {
      Navigator.of(context).pushReplacementNamed('/dashboard');
    } else {
      Navigator.of(context).pushReplacementNamed('/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _loading ? const CircularProgressIndicator() : const SizedBox.shrink(),
      ),
    );
  }
}
 
