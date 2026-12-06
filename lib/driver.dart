// Driver screens — locked designs, English only.
import 'package:flutter/material.dart';
import 'models.dart';
import 'widgets.dart';

class DriverShell extends StatelessWidget {
  final AppState state;
  const DriverShell({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    final s = state;
    switch (s.view) {
      case 'registration':
        return _scaffold(s, 'Driver Registration', _registration(context, s));
      case 'radar':
        return _scaffoldWithTabs(s, 1, _radar(s));
      case 'earnings':
        return _scaffoldWithTabs(s, 2, _earnings(s));
      case 'wallet':
        return _scaffoldWithTabs(s, 3, _wallet(context, s));
      case 'driverMenu':
        return _scaffoldWithTabs(s, 4, _menu(s));
      case 'driverProfile':
        return _scaffold(s, 'Driver Profile', _profile(s));
      case 'invite':
        return _scaffold(s, 'Invite & Earn', _invite(s));
      default:
        return _scaffoldWithTabs(s, 0, _home(s));
    }
  }

  Widget _scaffold(AppState s, String title, Widget body) {
    return Scaffold(
      appBar: AppBar(title: Text(title), leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => s.go('driverHome'))),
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
        type: BottomNavigationBarType.fixed,
        onTap: (i) {
          if (i == 0) s.go('driverHome');
          if (i == 1) s.go('radar');
          if (i == 2) s.go('earnings');
          if (i == 3) s.go('wallet');
          if (i == 4) s.go('driverMenu');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.radar), label: 'Radar'),
          BottomNavigationBarItem(icon: Icon(Icons.attach_money), label: 'Earnings'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Wallet'),
          BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Menu'),
        ],
      ),
    );
  }

  // ---- Registration Design 3: upload tiles grid. Pending until admin approves. ----
  Widget _registration(BuildContext context, AppState s) {
    final tiles = ['CNIC Front', 'CNIC Back', 'Driving License', 'Vehicle Photo', 'Vehicle Registration', 'Profile Photo'];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFF2A2200), borderRadius: BorderRadius.circular(12)),
          child: const Text(
            'Upload your documents. Admin will check them and decide to accept or reject you before you can go online.',
            style: TextStyle(color: Colors.white),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Your vehicle type', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Pick the category that matches your vehicle:', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),
        ...{
          'Bike': '70cc, 125',
          'Scooty': 'scooter',
          'Rickshaw': 'auto rickshaw',
          'Car Mini': 'up to 800cc cars and all hatchbacks — Alto, Cultus, Mehran, Wagon R',
          'Car Sedan': 'above 800cc, sedan body only — Corolla, Civic, Yaris, City',
        }.entries.map((e) {
          final sel = s.regVehicle == e.key;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: InkWell(
              onTap: () {
                s.regVehicle = e.key;
                s.notifyListeners();
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: sel ? const Color(0xFF2A2200) : const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: sel ? const Color(yellow) : Colors.transparent, width: 2),
                ),
                child: Row(
                  children: [
                    Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off, color: const Color(yellow)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.key, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                          Text('e.g. ${e.value}', style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFF2A2200), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(yellow))),
          child: const Text(
            'How to choose:\n• Car Mini = cars up to 800cc, and ALL hatchback cars (Alto, Mehran, Wagon R, Cultus).\n• A hatchback is NEVER a Sedan, even if it is above 800cc.\n• Car Sedan = cars above 800cc with a sedan body only (Corolla, Civic, Yaris, City) — no hatchback.\nAdmin will check your vehicle documents and confirm or correct your category.',
            style: TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: tiles
              .map((t) => Container(
                    decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.cloud_upload, color: Color(yellow), size: 40),
                        const SizedBox(height: 8),
                        Text(t, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                        const Text('Tap to upload', style: TextStyle(color: Colors.white54, fontSize: 12)),
                      ],
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 20),
        YellowButton('Submit for Verification', () {
          // stays pending until admin approves
          s.go('driverHome');
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Documents submitted. Status: Pending approval.')));
        }),
        const SizedBox(height: 12),
        const Text('Status: Pending — you cannot go online until admin approves.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
      ],
    );
  }

  // ---- Driver online Design 4: bottom card with nearby requests ----
  Widget _home(AppState s) {
    final me = s.drivers.first;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: const Color(0xFF1A1A1A),
          child: Row(
            children: [
              const CircleAvatar(backgroundColor: Color(yellow), child: Icon(Icons.person, color: Colors.black)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.userName.isEmpty ? me.name : s.userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                    Text('${me.vehicle} • ${me.plate}', style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              Switch(
                value: me.online,
                activeColor: const Color(yellow),
                onChanged: (v) {
                  me.online = v;
                  s.notifyListeners();
                },
              ),
              Text(me.online ? 'Online' : 'Offline', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const Expanded(child: MapPanel(height: double.infinity, showRoute: true)),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(color: Color(0xFF141414), borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Nearby ride requests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _requestCard(s, 'Ali Raza', 'Chakwal City → Talagang Road', 200, 'Bike'),
              _requestCard(s, 'Sara Malik', 'Kallar Kahar → Chakwal City', 350, 'Car Mini'),
              const SizedBox(height: 8),
              YellowButton('Go to Radar (5 km)', () => s.go('radar')),
            ],
          ),
        ),
      ],
    );
  }

  // ---- Ride request Design 2: bottom pop-up ----
  Widget _requestCard(AppState s, String name, String route, int fare, String vehicle) {
    return Card(
      color: const Color(0xFF1A1A1A),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.person_pin, color: Color(yellow)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(route, style: const TextStyle(color: Colors.white70)),
                      Text('$vehicle • Request expires in 3 min', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ),
                Text('Rs $fare', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(yellow))),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: YellowButton('Accept', () {
                  s.pickup = route.split(' → ').first;
                  s.destination = route.split(' → ').last;
                  s.offeredFare = fare;
                  s.selectedOffer = Offer(s.drivers.first, fare);
                  s.rideStage = 'arrived';
                  s.go('driverHome');
                })),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: OutlinedButton(
                      onPressed: () {},
                      child: Text('Counter Rs ${fare + 50}', style: const TextStyle(color: Colors.white)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(onPressed: () {}, child: const Text('Ignore', style: TextStyle(color: Colors.redAccent))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---- Live radar Design 4: split map and passenger cards, 5 km ----
  Widget _radar(AppState s) {
    return Column(
      children: [
        const Expanded(child: MapPanel(height: double.infinity, showRoute: true)),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(color: Color(0xFF141414), borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Text('Live Radar — 5 km radius', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(yellow), borderRadius: BorderRadius.circular(12)),
                    child: const Text('3 passengers nearby', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _radarPassenger(s, 'Ali Raza', '1.2 km away • Bike • Rs 200'),
              _radarPassenger(s, 'Sara Malik', '2.8 km away • Car Mini • Rs 350'),
              _radarPassenger(s, 'Hassan Iqbal', '4.1 km away • Rickshaw • Rs 280'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _radarPassenger(AppState s, String name, String detail) {
    return Card(
      color: const Color(0xFF1A1A1A),
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: Color(yellow), child: Icon(Icons.person, color: Colors.black)),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(detail, style: const TextStyle(color: Colors.white70)),
        trailing: ElevatedButton(onPressed: () {}, child: const Text('Approach')),
      ),
    );
  }

  // ---- Earnings Design 4: total balance plus ride history ----
  Widget _earnings(AppState s) {
    final me = s.drivers.first;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: const Color(yellow), borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Balance', style: TextStyle(color: Colors.black87, fontSize: 16)),
              Text('Rs ${me.earnings.toInt()}', style: const TextStyle(color: Colors.black, fontSize: 34, fontWeight: FontWeight.bold)),
              Text('This week: Rs ${s.weeklyEarned.toInt()} / Target Rs ${s.weeklyTarget.toInt()}',
                  style: const TextStyle(color: Colors.black87)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LinearProgressIndicator(
          value: s.weeklyEarned / s.weeklyTarget,
          backgroundColor: const Color(0xFF333333),
          color: const Color(yellow),
          minHeight: 8,
        ),
        const SizedBox(height: 8),
        const Text('Weekly bonus target — complete it to earn a bonus.', style: TextStyle(color: Colors.white70)),
        const SectionTitle('Ride History'),
        ...s.history.map((r) => Card(
              color: const Color(0xFF1A1A1A),
              margin: const EdgeInsets.symmetric(vertical: 5),
              child: ListTile(
                title: Text('${r.pickup} → ${r.drop}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${r.vehicle} • ${r.status}'),
                trailing: Text('Rs ${r.fare}', style: const TextStyle(color: Color(yellow), fontWeight: FontWeight.bold)),
              ),
            )),
      ],
    );
  }

  // ---- Wallet Design 1: balance top ----
  Widget _wallet(BuildContext context, AppState s) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: const Color(yellow), borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Wallet Balance', style: TextStyle(color: Colors.black87, fontSize: 16)),
              Text('Rs ${s.walletBalance.toInt()}', style: const TextStyle(color: Colors.black, fontSize: 34, fontWeight: FontWeight.bold)),
              const Text('Commission at launch: 0%', style: TextStyle(color: Colors.black87)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        YellowButton('Deposit', () => _depositSheet(context, s)),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton(
            onPressed: () => _withdrawSheet(context, s),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(yellow), width: 2), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            child: const Text('Withdraw', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(yellow))),
          ),
        ),
        const SectionTitle('Recent Transactions'),
        ...s.deposits.map((d) => Card(
              color: const Color(0xFF1A1A1A),
              margin: const EdgeInsets.symmetric(vertical: 5),
              child: ListTile(
                leading: const Icon(Icons.account_balance, color: Color(yellow)),
                title: Text('Deposit — ${d.driver}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(d.status),
                trailing: Text('Rs ${d.amount}', style: const TextStyle(color: Color(yellow), fontWeight: FontWeight.bold)),
              ),
            )),
      ],
    );
  }

  // ---- Deposit Design 1: bank transfer only ----
  void _depositSheet(BuildContext ctx, AppState s) {
    final amount = TextEditingController();
    showModalBottomSheet(
      context: ctx,
      backgroundColor: const Color(0xFF141414),
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Deposit — Bank Transfer', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Send money to the company bank account. Admin will update your wallet after checking.',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Amount (Rs)')),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(12)),
              child: const Row(
                children: [
                  Icon(Icons.upload_file, color: Color(yellow)),
                  SizedBox(width: 10),
                  Text('Proof of Payment — upload deposit slip'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            YellowButton('Send', () {
              final v = int.tryParse(amount.text) ?? 0;
              if (v > 0) s.submitDeposit(v);
              Navigator.pop(context);
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ---- Withdraw Design 1: stacked form ----
  void _withdrawSheet(BuildContext ctx, AppState s) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: const Color(0xFF141414),
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Withdraw', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const TextField(decoration: InputDecoration(hintText: 'Bank')),
            const SizedBox(height: 10),
            const TextField(decoration: InputDecoration(hintText: 'Account Holder Name')),
            const SizedBox(height: 10),
            const TextField(decoration: InputDecoration(hintText: 'Bank Account Number'), keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            const TextField(decoration: InputDecoration(hintText: 'Amount (Rs)'), keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            YellowButton('Submit', () => Navigator.pop(context)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ---- Menu Design 3: full-screen big rows ----
  Widget _menu(AppState s) {
    final items = [
      ('Profile', Icons.person, () => s.go('driverProfile')),
      ('Invite & Earn', Icons.share, () => s.go('invite')),
      ('Registration', Icons.app_registration, () => s.go('registration')),
      ('Help & Support', Icons.help, () => s.go('driverHome')),
      ('Log Out', Icons.logout, () => s.logout()),
    ];
    return ListView(
      children: [
        const SectionTitle('Menu'),
        ...items.map((it) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: InkWell(
                onTap: it.$3,
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      Icon(it.$2, color: const Color(yellow), size: 30),
                      const SizedBox(width: 18),
                      Text(it.$1, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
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

  // ---- Driver profile Design 1: photo top ----
  Widget _profile(AppState s) {
    final me = s.drivers.first;
    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          color: const Color(0xFF1A1A1A),
          child: Column(
            children: [
              const CircleAvatar(radius: 52, backgroundColor: Color(yellow), child: Icon(Icons.person, size: 60, color: Colors.black)),
              const SizedBox(height: 12),
              Text(s.userName.isEmpty ? me.name : s.userName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              StarRow(me.rating, size: 22),
              Text('${me.vehicle} • ${me.plate}', style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Text(me.approved ? 'Status: Approved' : 'Status: Pending approval',
                  style: const TextStyle(color: Color(yellow), fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const SectionTitle('Details'),
        _rowItem('Total rides', '${me.rides}'),
        _rowItem('Earnings', 'Rs ${me.earnings.toInt()}'),
        _rowItem('Rating', me.rating.toStringAsFixed(1)),
        Padding(
          padding: const EdgeInsets.all(16),
          child: YellowButton('Log Out', () => s.logout()),
        ),
      ],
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

  // ---- Invite Design 1: share link card ----
  Widget _invite(AppState s) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                const Icon(Icons.card_giftcard, color: Color(yellow), size: 56),
                const SizedBox(height: 12),
                const Text('Invite a driver, earn a bonus', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Share your link. When a driver joins and completes rides, you get a bonus.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(10)),
                  child: const Text('ridoo.app/invite/AHMED123', textAlign: TextAlign.center, style: TextStyle(color: Color(yellow), fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          YellowButton('Share Link', () {}),
        ],
      ),
    );
  }
}
