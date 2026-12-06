// Rido-O shared state and models. All text English only.
import 'package:flutter/foundation.dart';

const int yellow = 0xFFFFC400;

class DriverInfo {
  String name;
  double rating;
  String vehicle;
  String plate;
  String type; // Bike, Rickshaw, Car
  bool female;
  int etaMin;
  bool online;
  bool approved;
  bool suspended;
  double earnings;
  int rides;
  DriverInfo({
    required this.name,
    required this.rating,
    required this.vehicle,
    required this.plate,
    required this.type,
    this.female = false,
    this.etaMin = 3,
    this.online = true,
    this.approved = true,
    this.suspended = false,
    this.earnings = 0,
    this.rides = 0,
  });
}

class Offer {
  DriverInfo driver;
  int price;
  Offer(this.driver, this.price);
}

class RideRecord {
  String id;
  String pickup;
  String drop;
  String vehicle;
  int fare;
  String status; // Completed, Cancelled, In Progress
  DateTime date;
  String driverName;
  double rating;
  RideRecord({
    required this.id,
    required this.pickup,
    required this.drop,
    required this.vehicle,
    required this.fare,
    required this.status,
    required this.date,
    required this.driverName,
    this.rating = 0,
  });
}

class DepositReq {
  String driver;
  int amount;
  String status; // Pending, Approved
  DepositReq(this.driver, this.amount, this.status);
}

class ComplaintItem {
  String id;
  String passenger;
  String driver;
  String issue;
  String status; // Open, In Progress, Resolved
  ComplaintItem(this.id, this.passenger, this.driver, this.issue, this.status);
}

class NotifItem {
  String title;
  String body;
  String time;
  String category; // Rides, Payments, Offers
  NotifItem(this.title, this.body, this.time, this.category);
}

class AppState extends ChangeNotifier {
  // ---- session ----
  String role = ''; // passenger | driver | admin
  bool loggedIn = false;
  String userName = '';
  String userPhone = '';
  String view = 'splash';
  int paxTab = 0; // 0 home, 1 rides, 2 menu
  int driverTab = 0; // 0 home, 1 radar, 2 earnings, 3 wallet, 4 menu
  int adminTab = 0; // 0 dashboard, 1 verify, 2 rides, 3 complaints, 4 settings

  // Public way for UI code to re-render after mutating a field directly.
  // (notifyListeners is protected in ChangeNotifier, so screens must not
  // call it from outside the class.)
  void refresh() {
    notifyListeners();
  }

  void go(String v) {
    view = v;
    notifyListeners();
  }

  void login(String r, String name, String phone) {
    role = r;
    userName = name;
    userPhone = phone;
    loggedIn = true;
    view = r == 'passenger'
        ? 'paxHome'
        : r == 'driver'
            ? 'driverHome'
            : 'adminHome';
    notifyListeners();
  }

  void logout() {
    role = '';
    loggedIn = false;
    userName = '';
    userPhone = '';
    view = 'role';
    notifyListeners();
  }

  // ---- booking ----
  String pickup = 'Chakwal City';
  String destination = '';
  String vehicle = 'Car Mini';
  double distanceKm = 8.0;
  int suggestedFare = 200;
  int offeredFare = 200;
  bool searching = false;
  List<Offer> offers = [];
  Offer? selectedOffer;
  String rideStage = ''; // searching, offers, arrived, onride, completed
  int offerCountdown = 60;
  bool femaleOnly = false;

  int baseFare(String v) {
    if (v == 'Bike' || v == 'Scooty') return 60;
    if (v == 'Rickshaw') return 80;
    if (v == 'Car Sedan') return 150;
    return 120; // Car Mini
  }

  int perKm(String v) {
    if (v == 'Bike' || v == 'Scooty') return 30;
    if (v == 'Rickshaw') return 40;
    if (v == 'Car Sedan') return 100;
    return 60; // Car Mini
  }

  int calcFare(String v, double km) {
    int f = baseFare(v) + (perKm(v) * km).round();
    if (surgeOn) f = (f * (100 + surgePct) / 100).round();
    return f;
  }

  bool get surgeOn {
    final h = DateTime.now().hour;
    return (h >= 7 && h < 9) || (h >= 17 && h < 20);
  }

  void updateFare() {
    suggestedFare = calcFare(vehicle, distanceKm);
    offeredFare = suggestedFare;
    notifyListeners();
  }

  void findDriver() {
    searching = true;
    rideStage = 'searching';
    offers = [];
    updateFare();
    // drivers matching vehicle + female filter + online + approved
    final pool = drivers
        .where((d) =>
            d.type == vehicle &&
            d.online &&
            d.approved &&
            !d.suspended &&
            (!femaleOnly || d.female))
        .toList();
    for (final d in pool) {
      offers.add(Offer(d, offeredFare + (d.rating >= 4.8 ? 20 : 0)));
    }
    if (offers.isEmpty) {
      offers.add(Offer(
          DriverInfo(
              name: 'No driver nearby',
              rating: 0,
              vehicle: vehicle,
              plate: '',
              type: vehicle,
              online: false),
          offeredFare));
    }
    rideStage = 'offers';
    offerCountdown = 60;
    notifyListeners();
  }

  void raiseFare(int by) {
    offeredFare += by;
    for (final o in offers) {
      o.price = offeredFare;
    }
    notifyListeners();
  }

  void acceptOffer(Offer o) {
    selectedOffer = o;
    rideStage = 'arrived';
    searching = false;
    notifyListeners();
  }

  void startRide() {
    rideStage = 'onride';
    notifyListeners();
  }

  void completeRide() {
    rideStage = 'completed';
    if (selectedOffer != null) {
      history.insert(
          0,
          RideRecord(
            id: 'RD-${1000 + history.length}',
            pickup: pickup,
            drop: destination.isEmpty ? 'Talagang Road' : destination,
            vehicle: vehicle,
            fare: selectedOffer!.price,
            status: 'Completed',
            date: DateTime.now(),
            driverName: selectedOffer!.driver.name,
          ));
      selectedOffer!.driver.earnings += selectedOffer!.price * 0.9;
      selectedOffer!.driver.rides += 1;
    }
    notifyListeners();
  }

  void rateRide(double stars) {
    if (history.isNotEmpty) history.first.rating = stars;
    if (selectedOffer != null) {
      final d = selectedOffer!.driver;
      d.rating = ((d.rating * 10) + stars) / 11;
      if (d.rating < 3) d.suspended = true; // auto-suspend below 3
    }
    selectedOffer = null;
    rideStage = '';
    view = 'paxHome';
    paxTab = 0;
    notifyListeners();
  }

  void cancelRide(String reason) {
    history.insert(
        0,
        RideRecord(
          id: 'RD-${1000 + history.length}',
          pickup: pickup,
          drop: destination.isEmpty ? 'Talagang Road' : destination,
          vehicle: vehicle,
          fare: offeredFare,
          status: 'Cancelled',
          date: DateTime.now(),
          driverName: selectedOffer?.driver.name ?? '-',
        ));
    selectedOffer = null;
    searching = false;
    offers = [];
    rideStage = '';
    view = 'paxHome';
    notifyListeners();
  }

  // ---- drivers pool ----
  List<DriverInfo> drivers = [
    DriverInfo(
        name: 'Ahmed Khan',
        rating: 4.8,
        vehicle: 'Suzuki Mehran',
        plate: 'LEA-4521',
        type: 'Car Mini',
        etaMin: 3,
        earnings: 15200,
        rides: 124),
    DriverInfo(
        name: 'Fatima Noor',
        rating: 4.9,
        vehicle: 'Toyota Corolla',
        plate: 'GB-7781',
        type: 'Car Sedan',
        female: true,
        etaMin: 5,
        earnings: 18900,
        rides: 141),
    DriverInfo(
        name: 'Bilal Ahmed',
        rating: 4.6,
        vehicle: 'Honda CD 70',
        plate: 'CKW-112',
        type: 'Bike',
        etaMin: 2,
        earnings: 8300,
        rides: 98),
    DriverInfo(
        name: 'Usman Ali',
        rating: 4.7,
        vehicle: 'Sazgar Rickshaw',
        plate: 'RKS-309',
        type: 'Rickshaw',
        etaMin: 4,
        earnings: 9400,
        rides: 87),
    DriverInfo(
        name: 'Ayesha Khan',
        rating: 4.8,
        vehicle: 'Honda CD 70',
        plate: 'CKW-540',
        type: 'Bike',
        female: true,
        etaMin: 6,
        earnings: 7100,
        rides: 76),
    DriverInfo(
        name: 'Sana Tariq',
        rating: 4.7,
        vehicle: 'Honda Scooty',
        plate: 'CKW-881',
        type: 'Scooty',
        female: true,
        etaMin: 4,
        earnings: 6500,
        rides: 69),
    DriverInfo(
        name: 'Omar Farooq',
        rating: 4.9,
        vehicle: 'Honda City',
        plate: 'GB-2210',
        type: 'Car Sedan',
        etaMin: 4,
        earnings: 21400,
        rides: 158),
  ];

  List<DriverInfo> pendingDrivers = [
    DriverInfo(
        name: 'Hassan Raza',
        rating: 0,
        vehicle: 'Suzuki Mehran',
        plate: 'LEA-9012',
        type: 'Car Mini',
        approved: false,
        online: false),
    DriverInfo(
        name: 'Zainab Bibi',
        rating: 0,
        vehicle: 'Honda CD 70',
        plate: 'CKW-773',
        type: 'Bike',
        female: true,
        approved: false,
        online: false),
  ];

  void approveDriver(DriverInfo d) {
    pendingDrivers.remove(d);
    d.approved = true;
    drivers.add(d);
    notifyListeners();
  }

  void rejectDriver(DriverInfo d) {
    pendingDrivers.remove(d);
    notifyListeners();
  }

  // ---- history / places / notifications ----
  List<RideRecord> history = [
    RideRecord(
        id: 'RD-1001',
        pickup: 'Chakwal City',
        drop: 'Talagang Road',
        vehicle: 'Car',
        fare: 250,
        status: 'Completed',
        date: DateTime.now().subtract(const Duration(days: 1)),
        driverName: 'Ahmed Khan',
        rating: 5),
    RideRecord(
        id: 'RD-1002',
        pickup: 'Kallar Kahar',
        drop: 'Chakwal City',
        vehicle: 'Bike',
        fare: 180,
        status: 'Completed',
        date: DateTime.now().subtract(const Duration(days: 3)),
        driverName: 'Bilal Ahmed',
        rating: 4),
    RideRecord(
        id: 'RD-1003',
        pickup: 'Chakwal City',
        drop: 'Balkasar',
        vehicle: 'Rickshaw',
        fare: 220,
        status: 'Cancelled',
        date: DateTime.now().subtract(const Duration(days: 5)),
        driverName: 'Usman Ali'),
  ];

  List<Map<String, String>> savedPlaces = [
    {'name': 'Home', 'address': 'Chakwal City'},
    {'name': 'Work', 'address': 'Talagang Road'},
  ];

  List<NotifItem> notifications = [
    NotifItem('Ride completed', 'Your ride with Ahmed Khan is complete. Fare Rs 250 paid in cash.', '2h ago', 'Rides'),
    NotifItem('Driver arrived', 'Ahmed Khan has arrived at your pickup point.', 'Yesterday', 'Rides'),
    NotifItem('Deposit approved', 'Your deposit of Rs 5,000 was approved and added to your wallet.', 'Yesterday', 'Payments'),
    NotifItem('New offer', 'A driver accepted your fare offer of Rs 200.', '2 days ago', 'Offers'),
  ];

  // ---- wallet ----
  double walletBalance = 12500;
  String regVehicle = 'Bike'; // vehicle type chosen at driver registration
  double weeklyTarget = 20000;
  double weeklyEarned = 15200;
  List<DepositReq> deposits = [
    DepositReq('Ahmed Khan', 5000, 'Pending'),
    DepositReq('Usman Ali', 3000, 'Pending'),
  ];

  void approveDeposit(DepositReq d) {
    d.status = 'Approved';
    walletBalance += d.amount;
    notifyListeners();
  }

  void submitDeposit(int amount) {
    deposits.insert(0, DepositReq(userName.isEmpty ? 'You' : userName, amount, 'Pending'));
    notifyListeners();
  }

  // ---- admin settings ----
  double commissionPct = 0; // launch 0%, then 5-10%
  int surgePct = 25;
  double radiusKm = 3;
  int requestExpiryMin = 3;
  int offerExpirySec = 60;

  // ---- complaints ----
  List<ComplaintItem> complaints = [
    ComplaintItem('CP-201', 'Ali Raza', 'Ahmed Khan', 'Driver was late', 'Open'),
    ComplaintItem('CP-202', 'Sara Malik', 'Bilal Ahmed', 'Wrong route taken', 'In Progress'),
    ComplaintItem('CP-203', 'Hassan Iqbal', 'Usman Ali', 'Overcharging', 'Resolved'),
  ];

  void resolveComplaint(ComplaintItem c) {
    c.status = 'Resolved';
    notifyListeners();
  }
}
