// Admin screens — locked designs, English only.
import 'package:flutter/material.dart';
import 'models.dart';
import 'widgets.dart';

class AdminShell extends StatelessWidget {
  final AppState state;
  const AdminShell({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    final s = state;
    switch (s.view) {
      case 'adminVerify':
        return _scaffoldWithTabs(s, 1, _verify(s));
      case 'adminRides':
        return _scaffoldWithTabs(s, 2, _rides(s));
      case 'adminComplaints':
        return _scaffoldWithTabs(s, 3, _complaints(s));
      case 'adminSettings':
        return _scaffoldWithTabs(s, 4, _settings(s));
      default:
        return _scaffoldWithTabs(s, 0, _dashboard(s));
    }
  }

  Widget _scaffoldWithTabs(AppState s, int tab, Widget body) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rido-O Admin'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => s.logout())],
      ),
      body: SafeArea(child: body),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        backgroundColor: Colors.black,
        selectedItemColor: const Color(yellow),
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        onTap: (i) {
          if (i == 0) s.go('adminHome');
          if (i == 1) s.go('adminVerify');
          if (i == 2) s.go('adminRides');
          if (i == 3) s.go('adminComplaints');
          if (i == 4) s.go('adminSettings');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.verified_user), label: 'Verify'),
          BottomNavigationBarItem(icon: Icon(Icons.directions_car), label: 'Rides'),
          BottomNavigationBarItem(icon: Icon(Icons.report), label: 'Complaints'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  // ---- Dashboard Design 4: charts focus ----
  Widget _dashboard(AppState s) {
    final completed = s.history.where((r) => r.status == 'Completed').length;
    final totalFare = s.history.fold<int>(0, (a, r) => a + r.fare);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            _dashStat('${s.drivers.length}', 'Drivers'),
            _dashStat('$completed', 'Rides'),
            _dashStat('Rs $totalFare', 'Revenue'),
          ],
        ),
        const SizedBox(height: 16),
        const Text('Rides per day', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const BarChart([12, 19, 15, 24, 18, 27, 22], ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']),
        const SizedBox(height: 16),
        const Text('Revenue per day (Rs)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const BarChart([3200, 5100, 4300, 6800, 5900, 7400, 6100], ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']),
        const SizedBox(height: 16),
        const Text('Pending deposit approvals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...s.deposits.where((d) => d.status == 'Pending').map((d) => Card(
              color: const Color(0xFF1A1A1A),
              margin: const EdgeInsets.symmetric(vertical: 5),
              child: ListTile(
                title: Text('${d.driver} — Rs ${d.amount}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Bank transfer — slip uploaded'),
                trailing: ElevatedButton(onPressed: () => s.approveDeposit(d), child: const Text('Approve')),
              ),
            )),
      ],
    );
  }

  Widget _dashStat(String value, String label) {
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

  // ---- Driver verification Design 1: table list ----
  Widget _verify(AppState s) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Driver Verification', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Check documents, then approve or reject. Drivers cannot go online until approved.',
            style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),
        if (s.pendingDrivers.isEmpty)
          const Card(
            color: Color(0xFF1A1A1A),
            child: Padding(padding: EdgeInsets.all(16), child: Text('No pending drivers.')),
          ),
        ...s.pendingDrivers.map((d) => Card(
              color: const Color(0xFF1A1A1A),
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(backgroundColor: Color(yellow), child: Icon(Icons.person, color: Colors.black)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text('${d.vehicle} • ${d.plate} • ${d.type}', style: const TextStyle(color: Colors.white70)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(12)),
                          child: const Text('Pending', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Vehicle category — check the vehicle registration document, confirm or correct before approving:',
                              style: TextStyle(color: Colors.white70, fontSize: 13)),
                          const SizedBox(height: 6),
                          const Text('Rule: Car Mini = up to 800cc + all hatchbacks. Car Sedan = above 800cc, sedan body only. A hatchback is NEVER a Sedan.',
                              style: TextStyle(color: Color(yellow), fontSize: 13)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: ['Bike', 'Scooty', 'Rickshaw', 'Car Mini', 'Car Sedan'].map((v) {
                              final sel = d.type == v;
                              return ChoiceChip(
                                label: Text(v),
                                selected: sel,
                                selectedColor: const Color(yellow),
                                labelStyle: TextStyle(color: sel ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                                onSelected: (_) {
                                  d.type = v;
                                  s.notifyListeners();
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: YellowButton('Approve', () => s.approveDriver(d))),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: OutlinedButton(
                              onPressed: () => s.rejectDriver(d),
                              style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.redAccent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                              child: const Text('Reject', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 16),
        const Text('Approved drivers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ...s.drivers.map((d) => Card(
              color: const Color(0xFF1A1A1A),
              margin: const EdgeInsets.symmetric(vertical: 5),
              child: ListTile(
                title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${d.vehicle} • Rating ${d.rating.toStringAsFixed(1)}${d.suspended ? ' • SUSPENDED' : ''}'),
                trailing: const Icon(Icons.check_circle, color: Colors.green),
              ),
            )),
      ],
    );
  }

  // ---- Rides list Design 1: table with filters ----
  Widget _rides(AppState s) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(hintText: 'Search rides, drivers...'),
                onChanged: (_) {},
              ),
            ),
            const SizedBox(width: 10),
            const Chip(label: Text('All'), backgroundColor: Color(yellow), labelStyle: TextStyle(color: Colors.black)),
          ],
        ),
        const SizedBox(height: 12),
        ...s.history.map((r) => Card(
              color: const Color(0xFF1A1A1A),
              margin: const EdgeInsets.symmetric(vertical: 5),
              child: ListTile(
                title: Text('${r.id} — ${r.pickup} → ${r.drop}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${r.driverName} • ${r.vehicle} • ${r.status}'),
                trailing: Text('Rs ${r.fare}', style: const TextStyle(color: Color(yellow), fontWeight: FontWeight.bold)),
              ),
            )),
      ],
    );
  }

  // ---- Complaints Design 1: table list ----
  Widget _complaints(AppState s) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Complaints', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...s.complaints.map((c) => Card(
              color: const Color(0xFF1A1A1A),
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                title: Text('${c.id} — ${c.issue}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${c.passenger} • Driver: ${c.driver}'),
                trailing: c.status == 'Resolved'
                    ? const Chip(label: Text('Resolved'), backgroundColor: Colors.green)
                    : ElevatedButton(onPressed: () => s.resolveComplaint(c), child: const Text('Resolve')),
              ),
            )),
      ],
    );
  }

  // ---- Settings Design 3: big sliders ----
  Widget _settings(AppState s) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Admin Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        _slider('Commission (%) — launch 0%, then 5–10%', s.commissionPct, 0, 20, (v) {
          s.commissionPct = v;
          s.notifyListeners();
        }),
        _slider('Surge (%)', s.surgePct.toDouble(), 0, 100, (v) {
          s.surgePct = v.round();
          s.notifyListeners();
        }),
        _slider('Search radius (km)', s.radiusKm, 1, 10, (v) {
          s.radiusKm = v;
          s.notifyListeners();
        }),
        _slider('Request expiry (minutes)', s.requestExpiryMin.toDouble(), 1, 10, (v) {
          s.requestExpiryMin = v.round();
          s.notifyListeners();
        }),
        _slider('Offer expiry (seconds)', s.offerExpirySec.toDouble(), 15, 120, (v) {
          s.offerExpirySec = v.round();
          s.notifyListeners();
        }),
        const SizedBox(height: 8),
        const Text('Fare formula', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Bike: Rs 60 + Rs 30/km\nScooty: Rs 60 + Rs 30/km\nRickshaw: Rs 80 + Rs 40/km\nCar Mini: Rs 120 + Rs 60/km\nCar Sedan: Rs 150 + Rs 100/km', style: TextStyle(color: Colors.white70, fontSize: 15)),
        const SizedBox(height: 16),
        YellowButton('Save Settings', () {}),
        const SizedBox(height: 12),
        const Text('Launch area: Whole Chakwal district. Cash only. Android only.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
      ],
    );
  }

  Widget _slider(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
              Text(value.toStringAsFixed(value % 1 == 0 ? 0 : 1), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(yellow))),
            ],
          ),
          Slider(value: value, min: min, max: max, activeColor: const Color(yellow), onChanged: onChanged),
        ],
      ),
    );
  }
}
