// Passenger screens — locked designs, English only.
import 'package:flutter/material.dart';
import 'models.dart';
import 'widgets.dart';

class PassengerShell extends StatelessWidget {
  final AppState state;
  const PassengerShell({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    final s = state;
    switch (s.view) {
      case 'paxProfile':
        return _scaffold(s, 'Profile', _profile(s));
      case 'savedPlaces':
        return _scaffold(s, 'Saved Places', _savedPlaces(s));
      case 'sos':
        return _scaffold(s, 'SOS / Emergency', _sos(s));
      case 'help':
        return _scaffold(s, 'Help & Support', _help(s));
      case 'notifications':
        return _scaffold(s, 'Notifications', _notifications(s));
      case 'rideDetails':
        return _scaffold(s, 'Ride Details', _rideDetails(s));
      case 'paxRides':
        return _scaffoldWithTabs(s, 1, _rideHistory(s));
      case 'paxMenu':
        return _scaffoldWithTabs(s, 2, _menu(s));
      default:
        return _scaffoldWithTabs(s, 0, _home(s));
    }
  }

  Widget _scaffold(AppState s, String title, Widget body) {
    return Scaffold(
      appBar: AppBar(title: Text(title), leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => s.go('paxHome'))),
      body: body,
    );
  }

  Widget _scaffoldWithTabs(AppState s, int tab, Widget body) {
    return Scaffold(
      body: SafeArea(child: body),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        backgroundColor: Colors.black,
        selectedItemColor: const Color(yellow),
        unselectedItemColor: Colors.white54,
        onTap: (i) {
          if (i == 0) s.go('paxHome');
          if (i == 1) s.go('paxRides');
          if (i == 2) s.go('paxMenu');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'My Rides'),
          BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Menu'),
        ],
      ),
    );
  }

  // ---- Home Design 2: map + bottom card ----
  Widget _home(AppState s) {
    if (s.rideStage == 'offers') return _offers(s);
    if (s.rideStage == 'arrived' || s.rideStage == 'onride') return _activeRide(s);
    if (s.rideStage == 'completed') return _rating(s);
    return Column(
      children: [
        Expanded(child: MapPanel(height: double.infinity, showRoute: s.destination.isNotEmpty)),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Color(0xFF141414),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _placeField(s.pickup, Icons.my_location, 'Pickup', (v) => s.pickup = v),
              const SizedBox(height: 10),
              _placeField(s.destination, Icons.location_on, 'Where do you want to go?', (v) {
                s.destination = v;
                s.updateFare();
              }),
              const SizedBox(height: 14),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: ['Bike', 'Scooty', 'Rickshaw', 'Car Mini', 'Car Sedan'].map((v) {
                  final sel = s.vehicle == v;
                  return ChoiceChip(
                    label: Text(v),
                    selected: sel,
                    selectedColor: const Color(yellow),
                    labelStyle: TextStyle(color: sel ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                    onSelected: (_) {
                      s.vehicle = v;
                      s.updateFare();
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _fareBtn(Icons.remove, () {
                    if (s.offeredFare > 50) {
                      s.offeredFare -= 10;
                      s.notifyListeners();
                    }
                  }),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        const Text('Your fare', style: TextStyle(color: Colors.white70)),
                        Text('Rs ${s.offeredFare}',
                            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Color(yellow))),
                        Text('Suggested: Rs ${s.suggestedFare}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                      ],
                    ),
                  ),
                  _fareBtn(Icons.add, () {
                    s.offeredFare += 10;
                    s.notifyListeners();
                  }),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Switch(
                    value: s.femaleOnly,
                    activeColor: const Color(yellow),
                    onChanged: (v) {
                      s.femaleOnly = v;
                      s.notifyListeners();
                    },
                  ),
                  const Text('Female driver only', style: TextStyle(fontSize: 15)),
                  const Spacer(),
                  if (s.surgeOn)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(12)),
                      child: Text('Peak hours +${s.surgePct}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              YellowButton('Find Driver', () => s.findDriver()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _placeField(String value, IconData icon, String hint, ValueChanged<String> onChanged) {
    return TextFormField(
      initialValue: value,
      decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: const Color(yellow))),
      onChanged: onChanged,
      style: const TextStyle(fontSize: 16),
    );
  }

  Widget _fareBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: const BoxDecoration(color: Color(yellow), shape: BoxShape.circle),
        child: Icon(icon, color: Colors.black, size: 30),
      ),
    );
  }

  // ---- Offers Design 1: cards list + Raise fare Design 4 split ----
  Widget _offers(AppState s) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: const Color(0xFF1A1A1A),
          child: Row(
            children: [
              const Icon(Icons.timer, color: Color(yellow)),
              const SizedBox(width: 8),
              Text('Offers expire in ${s.offerCountdown} sec', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              TextButton(onPressed: () => s.cancelRide('Changed my plan'), child: const Text('Cancel', style: TextStyle(color: Colors.redAccent))),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: s.offers.length,
            itemBuilder: (context, i) {
              final o = s.offers[i];
              return Card(
                color: const Color(0xFF1A1A1A),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: const Color(yellow),
                            child: Text(o.driver.name.isNotEmpty ? o.driver.name[0] : '?',
                                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(o.driver.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                                StarRow(o.driver.rating),
                                Text('${o.driver.vehicle} • ${o.driver.plate}', style: const TextStyle(color: Colors.white70)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Rs ${o.price}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(yellow))),
                              Text('${o.driver.etaMin} min away', style: const TextStyle(color: Colors.white70)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: YellowButton('Accept', () => s.acceptOffer(o)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 56,
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.white38),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: const Text('Ignore', style: TextStyle(color: Colors.white)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(color: Color(0xFF141414), borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          child: Row(
            children: [
              const Expanded(child: Text('No driver at your price? Raise the fare and re-broadcast.',
                  style: TextStyle(color: Colors.white70))),
              const SizedBox(width: 10),
              ElevatedButton(onPressed: () => s.raiseFare(20), child: const Text('+ Rs 20  Raise')),
            ],
          ),
        ),
      ],
    );
  }

  // ---- Active ride Design 4: split map and details ----
  Widget _activeRide(AppState s) {
    final o = s.selectedOffer!;
    final onRide = s.rideStage == 'onride';
    return Column(
      children: [
        Expanded(child: MapPanel(height: double.infinity, showRoute: true)),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(color: Color(0xFF141414), borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(yellow),
                    child: Text(o.driver.name[0], style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.driver.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        StarRow(o.driver.rating),
                        Text('${o.driver.vehicle} • ${o.driver.plate}', style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                  Text('Rs ${o.price}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(yellow))),
                ],
              ),
              const SizedBox(height: 12),
              Text(onRide ? 'On the way to your destination' : 'Driver is on the way to you — ${o.driver.etaMin} min',
                  style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.call, color: Color(yellow)),
                        label: const Text('Call Driver', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => s.go('sos'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                        child: const Text('SOS'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              YellowButton(onRide ? 'Complete Ride' : 'Start Ride', () {
                if (onRide) {
                  s.completeRide();
                } else {
                  s.startRide();
                }
              }),
              const SizedBox(height: 8),
              TextButton(onPressed: () => s.cancelRide('Changed my plan'), child: const Text('Cancel Ride (Free)', style: TextStyle(color: Colors.redAccent))),
            ],
          ),
        ),
      ],
    );
  }

  // ---- Rating Design 1: fare summary on top ----
  Widget _rating(AppState s) {
    final o = s.selectedOffer;
    final fare = o?.price ?? s.offeredFare;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            color: const Color(0xFF1A1A1A),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Fare Summary', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _fareRow('Base fare', 'Rs ${s.baseFare(s.vehicle)}'),
                  _fareRow('Distance (${s.distanceKm} km)', 'Rs ${(s.perKm(s.vehicle) * s.distanceKm).round()}'),
                  if (s.surgeOn) _fareRow('Peak hours (+${s.surgePct}%)', 'Included'),
                  const Divider(color: Colors.white24),
                  _fareRow('Total — Pay in Cash', 'Rs $fare', bold: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Rate ${o?.driver.name ?? 'your driver'}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) => IconButton(
              icon: const Icon(Icons.star, color: Color(yellow), size: 40),
              onPressed: () => s.rateRide((i + 1).toDouble()),
            )),
          ),
          const SizedBox(height: 8),
          const Text('Tap a star to submit your rating', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 20),
          YellowButton('Submit Rating', () => s.rateRide(5)),
        ],
      ),
    );
  }

  Widget _fareRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 15, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontSize: 15, fontWeight: bold ? FontWeight.bold : FontWeight.normal, color: bold ? const Color(yellow) : Colors.white)),
        ],
      ),
    );
  }

  // ---- Ride history Design 1: list rows ----
  Widget _rideHistory(AppState s) {
    return ListView(
      children: [
        const SectionTitle('My Rides — last 1 year'),
        ...s.history.map((r) => Card(
              color: const Color(0xFF1A1A1A),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: ListTile(
                title: Text('${r.pickup} → ${r.drop}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${r.vehicle} • ${r.driverName} • ${r.status}'),
                trailing: Text('Rs ${r.fare}', style: const TextStyle(color: Color(yellow), fontWeight: FontWeight.bold, fontSize: 16)),
                onTap: () => s.go('rideDetails'),
              ),
            )),
      ],
    );
  }

  // ---- Ride details Design 4: split map and details ----
  Widget _rideDetails(AppState s) {
    final r = s.history.first;
    return Column(
      children: [
        Expanded(child: MapPanel(height: double.infinity, showRoute: true)),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(color: Color(0xFF141414), borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${r.pickup} → ${r.drop}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Driver: ${r.driverName} • ${r.vehicle} • ${r.status}', style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Fare: Rs ${r.fare}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(yellow))),
                  StarRow(r.rating),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: YellowButton('Book Again', () => s.go('paxHome'))),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: OutlinedButton(onPressed: () => s.go('help'), child: const Text('Help', style: TextStyle(color: Colors.white))),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---- Menu Design 3 is driver menu; passenger menu is big rows too ----
  Widget _menu(AppState s) {
    final items = [
      ('Profile', Icons.person, () => s.go('paxProfile')),
      ('Saved Places', Icons.bookmark, () => s.go('savedPlaces')),
      ('Notifications', Icons.notifications, () => s.go('notifications')),
      ('Help & Support', Icons.help, () => s.go('help')),
      ('SOS / Emergency', Icons.emergency, () => s.go('sos')),
      ('Log Out', Icons.logout, () => s.logout()),
    ];
    return ListView(
      children: [
        const SectionTitle('Menu'),
        ...items.map((it) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: InkWell(
                onTap: it.$3,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      Icon(it.$2, color: const Color(yellow), size: 28),
                      const SizedBox(width: 16),
                      Text(it.$1, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      const Icon(Icons.chevron_right, color: Colors.white54),
                    ],
                  ),
                ),
              ),
            )),
      ],
    );
  }

  // ---- Profile Design 4: stats top ----
  Widget _profile(AppState s) {
    return ListView(
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(radius: 48, backgroundColor: Color(yellow), child: Icon(Icons.person, size: 56, color: Colors.black)),
        const SizedBox(height: 12),
        Text(s.userName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text(s.userPhone, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _statBox('${s.history.length}', 'Rides'),
              _statBox('4.8', 'Rating'),
              _statBox('Rs ${s.history.fold<int>(0, (a, r) => a + r.fare)}', 'Spent'),
            ],
          ),
        ),
        const SectionTitle('Account'),
        _rowItem('Name', s.userName),
        _rowItem('Phone', s.userPhone),
        _rowItem('Language', 'English'),
        _rowItem('Support hours', '8:00 AM – 10:00 PM'),
        Padding(
          padding: const EdgeInsets.all(16),
          child: YellowButton('Log Out', () => s.logout()),
        ),
      ],
    );
  }

  Widget _statBox(String value, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(yellow))),
            Text(label, style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }

  Widget _rowItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: const TextStyle(color: Colors.white70)), Text(value, style: const TextStyle(fontWeight: FontWeight.bold))],
      ),
    );
  }

  // ---- Saved places Design 4: map with pins ----
  Widget _savedPlaces(AppState s) {
    return Column(
      children: [
        const Expanded(child: MapPanel(height: double.infinity, showRoute: false)),
        ...s.savedPlaces.map((p) => Card(
              color: const Color(0xFF1A1A1A),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: ListTile(
                leading: Icon(p['name'] == 'Home' ? Icons.home : Icons.work, color: const Color(yellow)),
                title: Text(p['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(p['address']!),
                trailing: const Icon(Icons.chevron_right, color: Colors.white54),
              ),
            )),
        Padding(
          padding: const EdgeInsets.all(16),
          child: YellowButton('Add New Place', () {}),
        ),
      ],
    );
  }

  // ---- SOS Design 2: emergency options list ----
  Widget _sos(AppState s) {
    final options = [
      ('Call Police — 15', Icons.local_police),
      ('Call Ambulance — 1122', Icons.medical_services),
      ('Call Emergency Contact', Icons.contact_phone),
      ('Share Live Location', Icons.share_location),
    ];
    return ListView(
      children: [
        const SizedBox(height: 20),
        Center(
          child: Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
            child: const Center(child: Text('SOS', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white))),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Press SOS in an emergency', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        ...options.map((o) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: InkWell(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      Icon(o.$2, color: Colors.redAccent, size: 28),
                      const SizedBox(width: 16),
                      Text(o.$1, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      const Icon(Icons.chevron_right, color: Colors.white54),
                    ],
                  ),
                ),
              ),
            )),
      ],
    );
  }

  // ---- Help Design 4: split contact and FAQ ----
  Widget _help(AppState s) {
    return ListView(
      children: [
        const SectionTitle('Contact Support'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            color: const Color(0xFF1A1A1A),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Support: 8:00 AM – 10:00 PM', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Call: 0800-RIDOO', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 12),
                  YellowButton('Call Support', () {}),
                ],
              ),
            ),
          ),
        ),
        const SectionTitle('FAQ'),
        ...[
          'How do I pay? — Cash to the driver after the ride.',
          'Can I cancel a ride? — Yes, cancel is free.',
          'How does fare negotiation work? — You offer a fare, drivers accept or counter-offer.',
          'Is there a female driver option? — Yes, turn on Female driver only.',
        ].map((q) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(12)),
                child: Text(q, style: const TextStyle(fontSize: 15)),
              ),
            )),
      ],
    );
  }

  // ---- Notifications Design 4: filter tabs and list ----
  Widget _notifications(AppState s) {
    const tabs = ['All', 'Rides', 'Payments', 'Offers'];
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: tabs
                .map((t) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                      child: ChoiceChip(
                        label: Text(t),
                        selected: t == 'All',
                        selectedColor: const Color(yellow),
                        labelStyle: TextStyle(color: t == 'All' ? Colors.black : Colors.white),
                        onSelected: (_) {},
                      ),
                    ))
                .toList(),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: s.notifications.length,
            itemBuilder: (context, i) {
              final n = s.notifications[i];
              return Card(
                color: const Color(0xFF1A1A1A),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.notifications, color: Color(yellow)),
                  title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${n.body}\n${n.time}', style: const TextStyle(color: Colors.white70)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
