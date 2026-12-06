// Shared widgets: dark map placeholder (no live Maps API key yet), buttons, cards.
import 'package:material_ui/material_ui.dart';
import 'models.dart';

class YellowButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color bg;
  final Color fg;
  const YellowButton(this.label, this.onTap, {this.bg = const Color(yellow), this.fg = Colors.black, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

/// Dark map placeholder: dark streets grid, yellow route line, pins.
/// Clearly labelled as a map preview — live Google Maps needs the Maps API key.
class MapPanel extends StatelessWidget {
  final double height;
  final bool showRoute;
  final List<String> pins;
  const MapPanel({this.height = 260, this.showRoute = true, this.pins = const ['Home', 'Work'], super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      color: const Color(0xFF111111),
      child: Stack(
        children: [
          CustomPaint(size: Size.infinite, painter: _MapPainter(showRoute: showRoute)),
          if (pins.isNotEmpty)
            const Positioned(left: 24, top: 40, child: _Pin('P', Colors.green)),
          const Positioned(right: 60, top: 90, child: _Pin('D', Color(yellow))),
          Positioned(
            left: 12,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
              child: const Text('Map preview — live Google Maps needs API key',
                  style: TextStyle(color: Colors.white54, fontSize: 11)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  final String label;
  final Color color;
  const _Pin(this.label, this.color);
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.black, width: 2)),
          child: Center(child: Text(label, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
        ),
        Container(width: 3, height: 12, color: color),
      ],
    );
  }
}

class _MapPainter extends CustomPainter {
  final bool showRoute;
  _MapPainter({required this.showRoute});
  @override
  void paint(Canvas canvas, Size size) {
    final street = Paint()
      ..color = const Color(0xFF2A2A2A)
      ..strokeWidth = 10;
    final street2 = Paint()
      ..color = const Color(0xFF222222)
      ..strokeWidth = 6;
    // streets
    for (double y = size.height * 0.2; y < size.height; y += size.height * 0.25) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), street);
    }
    for (double x = size.width * 0.15; x < size.width; x += size.width * 0.22) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), street2);
    }
    // river/road curve
    final road = Paint()
      ..color = const Color(0xFF3A3A3A)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(0, size.height * 0.75)
      ..quadraticBezierTo(size.width * 0.5, size.height * 0.45, size.width, size.height * 0.6);
    canvas.drawPath(path, road);
    if (showRoute) {
      final route = Paint()
        ..color = const Color(yellow)
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke;
      final rp = Path()
        ..moveTo(size.width * 0.12, size.height * 0.25)
        ..quadraticBezierTo(size.width * 0.55, size.height * 0.55, size.width * 0.78, size.height * 0.42);
      canvas.drawPath(rp, route);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class StarRow extends StatelessWidget {
  final double rating;
  final double size;
  const StarRow(this.rating, {this.size = 18, super.key});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return Icon(
          i < rating.round() ? Icons.star : Icons.star_border,
          color: const Color(yellow),
          size: size,
        );
      }),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle(this.title, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
    );
  }
}

/// Simple bar chart for the admin dashboard (charts focus).
class BarChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  const BarChart(this.values, this.labels, {super.key});
  @override
  Widget build(BuildContext context) {
    final max = values.reduce((a, b) => a > b ? a : b);
    return Container(
      height: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (i) {
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  height: 100 * (values[i] / max),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(color: const Color(yellow), borderRadius: BorderRadius.circular(6)),
                ),
                const SizedBox(height: 6),
                Text(labels[i], style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          );
        }),
      ),
    );
  }
}
