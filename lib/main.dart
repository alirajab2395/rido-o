// Rido-O — real Flutter app. English only. Black + yellow #FFC400.
// Demo OTP code is 1234. Live Google Maps and real SMS OTP need the
// Maps API key + Firebase phone auth (paid via Blaze) — not live yet.
import 'package:material_ui/material_ui.dart';
import 'firebase_service.dart';
import 'models.dart';
import 'widgets.dart';
import 'passenger.dart';
import 'driver.dart';
import 'admin.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // No-op until the Firebase project exists (kUseFirebase in
  // firebase_service.dart). Then it connects real Phone OTP + Firestore.
  await FirebaseService.ensureInitialized();
  runApp(RidoApp(state: AppState()));
}

class RidoApp extends StatelessWidget {
  final AppState state;
  const RidoApp({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rido-O',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        primaryColor: const Color(yellow),
        colorScheme: const ColorScheme.dark(primary: Color(yellow), secondary: Color(yellow)),
        appBarTheme: const AppBarTheme(backgroundColor: Colors.black, foregroundColor: Colors.white),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(yellow), foregroundColor: Colors.black),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1A1A1A),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          hintStyle: const TextStyle(color: Colors.white38),
        ),
        textTheme: const TextTheme(bodyMedium: TextStyle(color: Colors.white)),
      ),
      home: ListenableBuilder(
        listenable: state,
        builder: (context, _) => _screenFor(state),
      ),
    );
  }

  Widget _screenFor(AppState s) {
    switch (s.view) {
      case 'splash':
        return SplashScreen(state: s);
      case 'role':
        return RoleScreen(state: s);
      case 'login':
        return LoginScreen(state: s);
      case 'otp':
        return OtpScreen(state: s);
      case 'paxHome':
      case 'paxRides':
      case 'paxMenu':
      case 'paxProfile':
      case 'savedPlaces':
      case 'sos':
      case 'help':
      case 'notifications':
      case 'rideDetails':
        return PassengerShell(state: s);
      case 'driverHome':
      case 'radar':
      case 'earnings':
      case 'wallet':
      case 'driverMenu':
      case 'driverProfile':
      case 'invite':
      case 'registration':
        return DriverShell(state: s);
      case 'adminHome':
      case 'adminVerify':
      case 'adminRides':
      case 'adminComplaints':
      case 'adminSettings':
        return AdminShell(state: s);
      default:
        return SplashScreen(state: s);
    }
  }
}

// ---------- Splash: his logo, black, centred, tagline ----------
class SplashScreen extends StatefulWidget {
  final AppState state;
  const SplashScreen({required this.state, super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && widget.state.view == 'splash') widget.state.go('role');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/logo.png', width: MediaQuery.of(context).size.width * 0.6),
            const SizedBox(height: 24),
            const Text('Chakwal Ki Apni Ride', style: TextStyle(color: Colors.white, fontSize: 18)),
          ],
        ),
      ),
    );
  }
}

// ---------- Role first: Rider or Driver (Design 2 Bold Dark) ----------
class RoleScreen extends StatelessWidget {
  final AppState state;
  const RoleScreen({required this.state, super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              Image.asset('assets/logo.png', width: 200),
              const SizedBox(height: 16),
              const Text('Welcome to Rido-O', textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Chakwal Ki Apni Ride', textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16)),
              const SizedBox(height: 60),
              YellowButton('I am a Rider', () {
                state.role = 'passenger';
                state.go('login');
              }),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () {
                    state.role = 'driver';
                    state.go('login');
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(yellow), width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('I am a Driver', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(yellow))),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  state.role = 'admin';
                  state.login('admin', 'Admin', '03000000000');
                },
                child: const Text('Admin Panel', style: TextStyle(color: Colors.white54)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Phone login (Design 2) ----------
class LoginScreen extends StatefulWidget {
  final AppState state;
  const LoginScreen({required this.state, super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _name = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final isDriver = widget.state.role == 'driver';
    return Scaffold(
      appBar: AppBar(title: Text(isDriver ? 'Driver Login' : 'Rider Login')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            const Text('Enter your mobile number', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('We will send a 4-digit OTP code by SMS.',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 24),
            TextField(
              controller: _name,
              decoration: const InputDecoration(hintText: 'Full name'),
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(hintText: '03XX-XXXXXXX', prefixText: '+92 '),
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 24),
            YellowButton('Send OTP', () {
              widget.state.userName = _name.text.isEmpty ? (isDriver ? 'Driver' : 'Rider') : _name.text;
              widget.state.userPhone = _phone.text.isEmpty ? '03001234567' : _phone.text;
              widget.state.go('otp');
            }),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => widget.state.go('role'),
              child: const Text('Back', style: TextStyle(color: Colors.white70)),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- OTP Design 4: bottom-sheet keypad. Demo code 1234. ----------
class OtpScreen extends StatefulWidget {
  final AppState state;
  const OtpScreen({required this.state, super.key});
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  String code = '';
  String error = '';

  @override
  void initState() {
    super.initState();
    // Real SMS only when the Firebase project is connected; otherwise
    // the demo code 1234 below stays in use.
    if (FirebaseService.useFirebase) {
      FirebaseService.instance.sendOtp(widget.state.userPhone);
    }
  }

  Future<void> _press(String d) async {
    if (code.length >= 4) return;
    setState(() {
      code += d;
      error = '';
    });
    if (code.length == 4) {
      bool ok;
      if (FirebaseService.useFirebase) {
        ok = await FirebaseService.instance.verifyOtp(code);
        if (!ok) {
          setState(() {
            error = FirebaseService.instance.lastError ??
                'Wrong code. Try again.';
            code = '';
          });
          return;
        }
      } else if (code == '1234') {
        ok = true;
      } else {
        setState(() {
          error = 'Wrong code. Try again. (Demo code: 1234)';
          code = '';
        });
        return;
      }
      if (ok) {
        final r = widget.state.role;
        widget.state.login(r, widget.state.userName, widget.state.userPhone);
        if (r == 'driver') widget.state.go('registration');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const MapPanel(height: double.infinity, showRoute: false),
          DraggableScrollableSheet(
            initialChildSize: 0.62,
            minChildSize: 0.5,
            maxChildSize: 0.85,
            builder: (context, scroll) {
              return Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF141414),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.all(24),
                child: ListView(
                  controller: scroll,
                  children: [
                    Center(child: Container(width: 48, height: 5, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(3)))),
                    const SizedBox(height: 20),
                    const Text('Enter OTP', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Code sent to ${widget.state.userPhone}', style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (i) {
                        return Container(
                          width: 56,
                          height: 64,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF222222),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: i < code.length ? const Color(yellow) : Colors.transparent, width: 2),
                          ),
                          child: Center(
                            child: Text(i < code.length ? code[i] : '',
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                          ),
                        );
                      }),
                    ),
                    if (error.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(error, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)),
                      ),
                    const SizedBox(height: 20),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9'])
                          _key(d, () => _press(d)),
                        TextButton(
                            onPressed: () {
                              if (FirebaseService.useFirebase) {
                                FirebaseService.instance
                                    .sendOtp(widget.state.userPhone);
                                setState(() {
                                  error = 'New code sent.';
                                  code = '';
                                });
                              }
                            },
                            child: const Text('Resend', style: TextStyle(color: Color(yellow)))),
                        _key('0', () => _press('0')),
                        IconButton(
                          icon: const Icon(Icons.backspace, color: Colors.white),
                          onPressed: () {
                            if (code.isNotEmpty) setState(() => code = code.substring(0, code.length - 1));
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FirebaseService.useFirebase
                        ? const Text('Enter the 4-digit code sent by SMS',
                            textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 12))
                        : const Text('Demo code: 1234 (real SMS OTP comes via Firebase, paid through Blaze)',
                            textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _key(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Center(child: Text(label, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
    );
  }
}
