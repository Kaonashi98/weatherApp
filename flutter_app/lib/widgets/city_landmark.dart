import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';

enum _Landmark {
  colosseum,
  duomo,
  bigBen,
  eiffel,
  alcala,
  brandenburg,
  canalHouses,
  atomium,
  stephansdom,
  tyn,
  parthenon,
  belem,
  haPenny,
  osloOpera,
  cityHall,
  nyhavn,
  helsinkiCathedral,
  culturePalace,
  grossmunster,
  liberty,
  griffith,
  cnTower,
  angel,
  obelisk,
  redeemer,
  tokyoTower,
  gwanghwamun,
  heavenTemple,
  orientalPearl,
  hongKong,
  marinaBay,
  goldenGate,
  burj,
  gateway,
  pyramids,
  sails,
}

/// Suggested cities use local vector art. No extra image requests or decodes.
class CityLandmarkTile extends StatelessWidget {
  const CityLandmarkTile({
    super.key,
    required this.city,
    required this.onPressed,
  });

  final String city;
  final VoidCallback onPressed;

  static (_Landmark?, String, Color) _details(String city, AppStrings s) =>
      switch (city) {
        'Roma' || 'Rome' => (
          _Landmark.colosseum,
          s.text('Italia', 'Italy'),
          const Color(0xFFBD5A2E),
        ),
        'Milano' || 'Milan' => (
          _Landmark.duomo,
          s.text('Italia', 'Italy'),
          const Color(0xFF3269B1),
        ),
        'Londra' || 'London' => (
          _Landmark.bigBen,
          s.text('Regno Unito', 'United Kingdom'),
          const Color(0xFF187E79),
        ),
        'Parigi' || 'Paris' => (
          _Landmark.eiffel,
          s.text('Francia', 'France'),
          const Color(0xFF8557BD),
        ),
        'Madrid' => (
          _Landmark.alcala,
          s.text('Spagna', 'Spain'),
          const Color(0xFFC24C68),
        ),
        'Berlino' || 'Berlin' => (
          _Landmark.brandenburg,
          s.text('Germania', 'Germany'),
          const Color(0xFF306ABB),
        ),
        'Amsterdam' => (
          _Landmark.canalHouses,
          s.text('Paesi Bassi', 'Netherlands'),
          const Color(0xFFBC6037),
        ),
        'Bruxelles' || 'Brussels' => (
          _Landmark.atomium,
          s.text('Belgio', 'Belgium'),
          const Color(0xFF5263B8),
        ),
        'Vienna' => (
          _Landmark.stephansdom,
          s.text('Austria', 'Austria'),
          const Color(0xFF158278),
        ),
        'Praga' || 'Prague' => (
          _Landmark.tyn,
          s.text('Cechia', 'Czechia'),
          const Color(0xFF8057BA),
        ),
        'Atene' || 'Athens' => (
          _Landmark.parthenon,
          s.text('Grecia', 'Greece'),
          const Color(0xFF2673B2),
        ),
        'Lisbona' || 'Lisbon' => (
          _Landmark.belem,
          s.text('Portogallo', 'Portugal'),
          const Color(0xFFB56A21),
        ),
        'Dublino' || 'Dublin' => (
          _Landmark.haPenny,
          s.text('Irlanda', 'Ireland'),
          const Color(0xFF1B8260),
        ),
        'Oslo' => (
          _Landmark.osloOpera,
          s.text('Norvegia', 'Norway'),
          const Color(0xFF3A6BB4),
        ),
        'Stoccolma' || 'Stockholm' => (
          _Landmark.cityHall,
          s.text('Svezia', 'Sweden'),
          const Color(0xFFBE4E64),
        ),
        'Copenaghen' || 'Copenhagen' => (
          _Landmark.nyhavn,
          s.text('Danimarca', 'Denmark'),
          const Color(0xFFB05A35),
        ),
        'Helsinki' => (
          _Landmark.helsinkiCathedral,
          s.text('Finlandia', 'Finland'),
          const Color(0xFF217B8E),
        ),
        'Varsavia' || 'Warsaw' => (
          _Landmark.culturePalace,
          s.text('Polonia', 'Poland'),
          const Color(0xFF8454AF),
        ),
        'Zurigo' || 'Zurich' => (
          _Landmark.grossmunster,
          s.text('Svizzera', 'Switzerland'),
          const Color(0xFF2D68B3),
        ),
        'New York' => (
          _Landmark.liberty,
          s.text('Stati Uniti', 'United States'),
          const Color(0xFF148075),
        ),
        'Los Angeles' => (
          _Landmark.griffith,
          s.text('Stati Uniti', 'United States'),
          const Color(0xFFB66328),
        ),
        'Toronto' => (
          _Landmark.cnTower,
          s.text('Canada', 'Canada'),
          const Color(0xFFBB4964),
        ),
        'Città del Messico' || 'Mexico City' => (
          _Landmark.angel,
          s.text('Messico', 'Mexico'),
          const Color(0xFF8656BB),
        ),
        'Buenos Aires' => (
          _Landmark.obelisk,
          s.text('Argentina', 'Argentina'),
          const Color(0xFF2B71B0),
        ),
        'Rio de Janeiro' => (
          _Landmark.redeemer,
          s.text('Brasile', 'Brazil'),
          const Color(0xFF218160),
        ),
        'Tokyo' => (
          _Landmark.tokyoTower,
          s.text('Giappone', 'Japan'),
          const Color(0xFFC44E55),
        ),
        'Seul' || 'Seoul' => (
          _Landmark.gwanghwamun,
          s.text('Corea del Sud', 'South Korea'),
          const Color(0xFF5365BA),
        ),
        'Pechino' || 'Beijing' => (
          _Landmark.heavenTemple,
          s.text('Cina', 'China'),
          const Color(0xFFBC5C30),
        ),
        'Shanghai' => (
          _Landmark.orientalPearl,
          s.text('Cina', 'China'),
          const Color(0xFF8757B7),
        ),
        'Hong Kong' => (
          _Landmark.hongKong,
          s.text('Cina', 'China'),
          const Color(0xFF197D85),
        ),
        'Singapore' => (
          _Landmark.marinaBay,
          s.text('Singapore', 'Singapore'),
          const Color(0xFF266ABB),
        ),
        'San Francisco' => (
          _Landmark.goldenGate,
          s.text('Stati Uniti', 'United States'),
          const Color(0xFFBD5236),
        ),
        'Dubai' => (
          _Landmark.burj,
          s.text('Emirati Arabi Uniti', 'United Arab Emirates'),
          const Color(0xFFA86D1E),
        ),
        'Mumbai' => (
          _Landmark.gateway,
          s.text('India', 'India'),
          const Color(0xFFB24C72),
        ),
        'Il Cairo' || 'Cairo' => (
          _Landmark.pyramids,
          s.text('Egitto', 'Egypt'),
          const Color(0xFFAF6B20),
        ),
        'Sydney' => (
          _Landmark.sails,
          s.text('Australia', 'Australia'),
          const Color(0xFF167F82),
        ),
        _ => (null, '', const Color(0xFF2858A3)),
      };

  /// The browser's scrollable list and the canvas share descriptions, paths
  /// and colours. Labels are always built in the currently selected language.
  static ({String country, String color, String outline}) illustration(
    String city,
    AppStrings strings,
  ) {
    final (landmark, country, accent) = _details(city, strings);
    return (
      country: country,
      color: '#${accent.toARGB32().toRadixString(16).substring(2)}',
      outline: landmark == null ? '' : _LandmarkPainter(landmark, accent).svg,
    );
  }

  @override
  Widget build(BuildContext context) {
    final (landmark, country, accent) = _details(city, context.strings);
    final scale = MediaQuery.textScalerOf(
      context,
    ).scale(1).clamp(1.0, double.infinity);
    final radius = BorderRadius.circular(14);
    final tile = Semantics(
      button: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: accent.withValues(alpha: .24)),
          gradient: LinearGradient(
            colors: [
              accent.withValues(alpha: .04),
              accent.withValues(alpha: .14),
            ],
          ),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          hoverColor: Colors.transparent,
          hoverDuration: Duration.zero,
          splashFactory: NoSplash.splashFactory,
          child: LayoutBuilder(
            builder: (context, box) {
              final width = box.maxWidth;
              final compact = width / scale < 225;
              final artWidth = (width * .33).clamp(42.0, 78.0);
              return ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (compact ? 78 : 68) * scale,
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    left: compact ? 9 : 15,
                    top: 4,
                    bottom: 4,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              city,
                              style: TextStyle(
                                fontSize: compact ? 14 : 16,
                                height: 1.16,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF152F55),
                              ),
                            ),
                            if (country.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                country,
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.15,
                                  color: Color(0xFF465979),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (landmark != null)
                        CustomPaint(
                          size: Size(artWidth, 60),
                          painter: _LandmarkPainter(landmark, accent),
                        )
                      else
                        const SizedBox(width: 8),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    // The grid shares a single Material per row. Standalone tiles also
    // need a surface for keyboard focus, touch and pointer feedback.
    return Material.maybeOf(context) == null
        ? Material(type: MaterialType.transparency, child: tile)
        : tile;
  }
}

class _LandmarkPainter extends CustomPainter {
  const _LandmarkPainter(this.landmark, this.color);
  final _Landmark landmark;
  final Color color;

  static final _outlines = <_Landmark, Path>{};
  static final _svg = <_Landmark, String>{};

  String get svg => _svg.putIfAbsent(landmark, () {
    final commands = StringBuffer();
    _draw(_Pen.svg(commands));
    return commands.toString();
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 78;
    canvas.translate(0, (size.height - 60 * scale) / 2);
    canvas.scale(scale);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.65;
    final tint = Paint()..color = color.withValues(alpha: .13);
    canvas.drawCircle(const Offset(38, 30), 24, tint);
    canvas.drawPath(
      _outlines.putIfAbsent(landmark, () {
        final path = Path();
        _draw(_Pen.canvas(path));
        return path;
      }),
      stroke,
    );
  }

  // Keep the original vector coordinates at every scale. One stroke for
  // the entire landmark instead of dozens of draw calls per tile.
  void _draw(_Pen outline) {
    void line(double x, double y, double u, double v) => outline
      ..moveTo(x, y)
      ..lineTo(u, v);
    void rect(double x, double y, double w, double h) =>
        outline.rect(x, y, w, h);
    void arch(double x, double y, double w, double h) {
      outline
        ..moveTo(x, y)
        ..relativeLineTo(0, -h)
        ..relativeCubicTo(0, -.7 * w, w, -.7 * w, w, 0)
        ..relativeLineTo(0, h);
    }

    void poly(List<double> xy) {
      outline.moveTo(xy[0], xy[1]);
      for (var i = 2; i < xy.length; i += 2) {
        outline.lineTo(xy[i], xy[i + 1]);
      }
    }

    void circle(double x, double y, double r) => outline.circle(x, y, r);
    void windows(double x, double y, int cols, int rows) {
      for (var i = 0; i < cols; i++) {
        for (var j = 0; j < rows; j++) {
          line(x + 6 * i, y + 6 * j, x + 6 * i, y + 6 * j + 2.5);
        }
      }
    }

    void dome(double x, double y, double r, {bool spire = true}) {
      outline
        ..moveTo(x - r, y)
        ..cubicTo(x - r, y - r * 1.35, x + r, y - r * 1.35, x + r, y)
        ..close();
      if (spire) line(x, y - r, x, y - r - 4);
    }

    line(6, 54, 67, 54);
    switch (landmark) {
      case _Landmark.colosseum:
        outline
          ..moveTo(10, 54)
          ..lineTo(10, 26)
          ..quadraticBezierTo(16, 16, 40, 15)
          ..lineTo(40, 23)
          ..lineTo(50, 23)
          ..lineTo(50, 29)
          ..lineTo(63, 31)
          ..lineTo(63, 54);
        line(10, 33, 40, 28);
        line(40, 28, 50, 28);
        line(10, 42, 63, 41);
        for (double x = 14; x < 60; x += 8) {
          arch(x, 54, 4, 6);
          arch(x, 40, 4, 3);
          if (x < 38) arch(x, 30 - (x - 14) / 6, 4, 3);
        }
      case _Landmark.duomo:
        for (final dx in [0.0, 10.0, 20.0]) {
          for (final sign in [-1, 1]) {
            final x = 37 + sign * dx;
            final y = 16 + dx * .8;
            line(x, y - 10, x, y - 4);
            line(x - 3, y + 5, x, y - 5);
            line(x + 3, y + 5, x, y - 5);
            line(x - 3, y + 5, x - 3, 54);
            line(x + 3, y + 5, x + 3, 54);
            if (dx > 0) line(x, y + 5, x - sign * 10, y - 3);
            arch(x - 2, 54, 4, 7);
            line(x, y + 9, x, y + 12);
            if (dx == 0) break;
          }
        }
        circle(37, 36, 3);
      case _Landmark.bigBen:
        rect(15, 21, 15, 33);
        line(13, 20, 32, 20);
        line(15, 20, 22.5, 8);
        line(30, 20, 22.5, 8);
        line(22.5, 5, 22.5, 10);
        circle(22.5, 28, 5);
        line(22.5, 25, 22.5, 28);
        line(22.5, 28, 25, 29);
        line(15, 35, 30, 35);
        for (double x = 19; x < 29; x += 4) {
          line(x, 39, x, 50);
        }
        rect(30, 39, 33, 15);
        for (double x = 34; x < 63; x += 7) {
          arch(x, 54, 4, 8);
          line(x, 39, x, 34);
        }
      case _Landmark.eiffel:
        for (final side in [-1, 1]) {
          outline
            ..moveTo(37, 10)
            ..quadraticBezierTo(37 + side * 3, 40, 37 + side * 22, 54)
            ..lineTo(37 + side * 12, 54)
            ..quadraticBezierTo(37 + side * 8, 45, 37, 45);
        }
        line(37, 5, 37, 10);
        line(33, 18, 41, 18);
        line(29, 31, 45, 31);
        line(23, 42, 51, 42);
        line(32, 32, 45, 41);
        line(42, 32, 29, 41);
      case _Landmark.alcala:
        rect(10, 29, 54, 25);
        rect(24, 22, 26, 7);
        line(8, 29, 66, 29);
        line(24, 22, 37, 15);
        line(37, 15, 50, 22);
        line(10, 34, 64, 34);
        for (double x = 12; x < 60; x += 11) {
          arch(x, 54, 6, 12);
        }
        for (final x in [14.0, 20.0, 54.0, 60.0]) {
          line(x, 29, x, 25);
        }
      case _Landmark.brandenburg:
        rect(10, 23, 54, 6);
        line(7, 22, 67, 22);
        line(8, 30, 66, 30);
        line(13, 19, 61, 19);
        for (double x = 12; x < 64; x += 9) {
          rect(x, 30, 4, 24);
          line(x - 1, 51, x + 5, 51);
        }
        rect(27, 15, 20, 4);
        for (double x = 28; x < 49; x += 6) {
          line(x, 15, x - 1, 10);
        }
        line(37, 13, 37, 7);
        line(33, 8, 41, 8);
      case _Landmark.canalHouses:
        for (final (x, h) in [(11.0, 24.0), (29.0, 14.0), (47.0, 21.0)]) {
          poly([
            x,
            54,
            x,
            h + 8,
            x + 4,
            h + 8,
            x + 4,
            h + 3,
            x + 8,
            h,
            x + 12,
            h + 3,
            x + 12,
            h + 8,
            x + 16,
            h + 8,
            x + 16,
            54,
          ]);
          line(x + 8, h + 5, x + 8, h + 7);
          windows(x + 5, h + 13, 2, 2);
          arch(x + 6, 54, 4, 5);
        }
      case _Landmark.atomium:
        const points = [
          Offset(37, 10),
          Offset(19, 19),
          Offset(55, 19),
          Offset(37, 27),
          Offset(19, 39),
          Offset(55, 39),
          Offset(37, 49),
        ];
        for (final (a, b) in [
          (0, 1),
          (0, 2),
          (0, 3),
          (1, 3),
          (2, 3),
          (1, 4),
          (2, 5),
          (3, 4),
          (3, 5),
          (4, 6),
          (5, 6),
          (3, 6),
        ]) {
          final d = (points[b] - points[a]).direction;
          final margin = Offset.fromDirection(d, 4);
          final start = points[a] + margin;
          final end = points[b] - margin;
          line(start.dx, start.dy, end.dx, end.dy);
        }
        for (final c in points) {
          circle(c.dx, c.dy, 4);
        }
        for (final x in [19.0, 55.0]) {
          line(x, 43, x, 54);
        }
      case _Landmark.stephansdom:
        poly([10, 54, 10, 37, 18, 23, 39, 23, 45, 36, 10, 37]);
        for (double x = 18; x < 39; x += 7) {
          poly([x, 27, x + 3, 32, x + 6, 27]);
        }
        poly([45, 54, 45, 28, 48, 28, 52, 6, 56, 28, 59, 28, 59, 54]);
        line(52, 30, 52, 36);
        for (double x = 14; x < 54; x += 9) {
          arch(x, 54, 4, 10);
        }
      case _Landmark.tyn:
        for (final x in [15.0, 49.0]) {
          rect(x, 29, 10, 25);
          poly([
            x - 2,
            29,
            x,
            19,
            x + 2,
            24,
            x + 5,
            7,
            x + 8,
            24,
            x + 10,
            19,
            x + 12,
            29,
          ]);
          line(x + 5, 34, x + 5, 39);
        }
        poly([25, 38, 37, 25, 49, 38]);
        circle(37, 36, 2);
        arch(33, 54, 8, 7);
      case _Landmark.parthenon:
        poly([8, 26, 37, 12, 66, 26, 8, 26, 8, 30, 66, 30, 66, 26]);
        poly([24, 22, 37, 16, 50, 22]);
        for (double x = 12; x <= 58; x += 9) {
          rect(x, 30, 4, 20);
        }
        line(9, 50, 65, 50);
        line(7, 52, 67, 52);
      case _Landmark.belem:
        rect(15, 21, 24, 33);
        for (double x = 12; x < 42; x += 5) {
          rect(x, 17, 3, 4);
        }
        for (final x in [19.0, 26.0, 33.0]) {
          arch(x, 32, 3, 4);
        }
        rect(13, 32, 28, 4);
        rect(39, 42, 23, 12);
        for (double x = 42; x < 60; x += 7) {
          arch(x, 54, 4, 5);
        }
        arch(23, 54, 8, 10);
        poly([53, 42, 53, 35, 57, 29, 61, 35, 61, 42]);
        line(27, 17, 27, 6);
        poly([27, 6, 35, 9, 27, 11]);
      case _Landmark.haPenny:
        for (final y in [45.0, 51.0]) {
          outline
            ..moveTo(7, y)
            ..quadraticBezierTo(37, y - 33, 67, y);
        }
        for (double x = 12; x < 65; x += 5) {
          final y = 28.5 + (x - 37) * (x - 37) * .01833;
          line(x, y, x, y + 6);
        }
        for (final x in [16.0, 37.0, 58.0]) {
          final y = x == 37 ? 28.0 : 36.0;
          line(x, y, x, y - 12);
          circle(x, y - 15, 2.4);
        }
        line(18, 48, 30, 48);
        line(36, 45, 49, 45);
      case _Landmark.osloOpera:
        poly([7, 54, 45, 22, 65, 43, 65, 54]);
        poly([16, 46, 16, 29, 37, 29]);
        poly([23, 29, 25, 19, 40, 19, 42, 25]);
        poly([20, 54, 55, 33, 45, 54]);
        for (double x = 51; x < 64; x += 4) {
          line(x, 53, x, x - 22);
        }
      case _Landmark.cityHall:
        rect(12, 36, 37, 18);
        for (double x = 16; x < 46; x += 8) {
          arch(x, 54, 5, 8);
        }
        rect(49, 23, 11, 31);
        rect(47, 19, 15, 4);
        poly([49, 19, 50, 14, 54.5, 8, 59, 14, 60, 19]);
        line(54.5, 8, 54.5, 4);
        line(54.5, 29, 54.5, 37);
        windows(17, 39, 5, 1);
      case _Landmark.nyhavn:
        for (final (x, h) in [(10.0, 25.0), (24.0, 18.0), (38.0, 26.0)]) {
          poly([x, 50, x, h + 7, x + 6, h, x + 12, h + 7, x + 12, 50]);
          windows(x + 3, h + 11, 2, 2);
        }
        poly([37, 46, 66, 46, 61, 51, 43, 51, 37, 46]);
        poly([55, 46, 55, 18, 65, 42, 55, 42]);
      case _Landmark.helsinkiCathedral:
        dome(37, 22, 8);
        rect(29, 22, 16, 8);
        for (final x in [16.0, 58.0]) {
          dome(x, 31, 5);
          rect(x - 5, 31, 10, 19);
          line(x, 36, x, 44);
        }
        poly([20, 37, 37, 28, 54, 37, 20, 37]);
        for (double x = 25; x < 52; x += 6) {
          line(x, 37, x, 50);
        }
        line(10, 50, 64, 50);
      case _Landmark.culturePalace:
        for (final side in [-1, 1]) {
          double x(double d) => 37 + side * d;
          poly([
            x(27),
            54,
            x(27),
            40,
            x(17),
            40,
            x(17),
            32,
            x(11),
            32,
            x(11),
            21,
            x(7),
            21,
            x(7),
            15,
            37,
            10,
          ]);
        }
        line(37, 10, 37, 4);
        circle(37, 20, 3);
        windows(31, 27, 3, 3);
        for (final x in [14.0, 23.0, 51.0, 60.0]) {
          line(x, 44, x, 50);
        }
        arch(34, 54, 6, 4);
      case _Landmark.grossmunster:
        for (final x in [17.0, 45.0]) {
          rect(x, 23, 12, 31);
          dome(x + 6, 22, 6);
          line(x + 6, 27, x + 6, 34);
          line(x, 38, x + 12, 38);
          arch(x + 4, 54, 4, 7);
        }
        poly([29, 36, 37, 28, 45, 36]);
        circle(37, 39, 3);
        arch(34, 54, 6, 5);
      case _Landmark.liberty:
        rect(24, 49, 26, 5);
        poly([
          28,
          49,
          30,
          37,
          28,
          28,
          21,
          18,
          24,
          16,
          33,
          23,
          42,
          23,
          46,
          32,
          44,
          37,
          46,
          49,
        ]);
        circle(37, 18, 4);
        for (final (x, y) in [
          (28.0, 15.0),
          (31.0, 10.0),
          (37.0, 8.0),
          (43.0, 10.0),
          (46.0, 15.0),
        ]) {
          line(37 + (x - 37) * .6, 18 + (y - 18) * .6, x, y);
        }
        poly([22, 17, 19, 12, 25, 12, 22, 17]);
        poly([22, 10, 20, 8, 23, 4, 24, 9]);
        poly([43, 36, 49, 25, 53, 28, 47, 38, 43, 36]);
        line(40, 27, 33, 41);
        line(40, 36, 38, 46);
      case _Landmark.griffith:
        dome(37, 30, 12, spire: false);
        rect(23, 30, 28, 24);
        for (final x in [15.0, 59.0]) {
          dome(x, 40, 6, spire: false);
          rect(x - 6, 40, 12, 14);
        }
        rect(26, 35, 22, 4);
        for (double x = 28; x <= 47; x += 6) {
          line(x, 39, x, 54);
        }
      case _Landmark.cnTower:
        line(35, 6, 35, 18);
        rect(32, 18, 6, 4);
        poly([32, 22, 24, 25, 27, 30, 43, 30, 46, 25, 38, 22]);
        line(25, 26, 45, 26);
        poly([32, 30, 28, 54, 42, 54, 38, 30]);
        line(35, 34, 35, 52);
        rect(13, 40, 10, 14);
        rect(48, 35, 10, 19);
        rect(58, 43, 6, 11);
      case _Landmark.angel:
        rect(22, 50, 30, 4);
        rect(29, 46, 16, 4);
        rect(34, 25, 6, 21);
        rect(31, 22, 12, 3);
        circle(37, 11, 2);
        poly([
          34,
          16,
          21,
          9,
          26,
          16,
          34,
          19,
          37,
          22,
          40,
          19,
          48,
          14,
          52,
          6,
          40,
          15,
        ]);
        line(37, 14, 37, 19);
        line(41, 16, 51, 19);
        line(32, 16, 24, 20);
      case _Landmark.obelisk:
        poly([31, 54, 34, 14, 37, 7, 40, 14, 43, 54]);
        line(34, 14, 40, 14);
        line(37, 14, 37, 54);
        for (final x in [11.0, 49.0]) {
          rect(x, 39, 14, 15);
          rect(x + 3, 34, 8, 5);
          windows(x + 4, 42, 2, 2);
        }
      case _Landmark.redeemer:
        circle(37, 14, 4);
        poly([
          29,
          45,
          32,
          25,
          12,
          23,
          10,
          19,
          30,
          19,
          37,
          21,
          44,
          19,
          64,
          19,
          62,
          23,
          42,
          25,
          45,
          45,
          29,
          45,
        ]);
        line(37, 26, 35, 40);
        line(39, 32, 40, 40);
        rect(25, 45, 24, 4);
        poly([11, 54, 25, 49, 49, 49, 63, 54]);
      case _Landmark.tokyoTower:
        line(37, 6, 37, 16);
        rect(33, 16, 8, 4);
        rect(26, 33, 22, 5);
        for (final sign in [-1, 1]) {
          double x(double v) => 37 + sign * v;
          poly([x(2), 20, x(7), 33, x(9), 38, x(18), 54, x(11), 54, x(4), 38]);
          line(x(12), 45, x(-6), 38);
          line(x(3), 22, x(-6), 32);
        }
        line(23, 47, 51, 47);
      case _Landmark.gwanghwamun:
        rect(13, 40, 48, 14);
        for (final x in [18.0, 33.0, 48.0]) {
          arch(x, 54, 8, 6);
        }
        rect(18, 30, 38, 10);
        rect(25, 18, 24, 7);
        for (final (x, y) in [(12.0, 31.0), (18.0, 19.0)]) {
          poly([
            x,
            y - 4,
            x + 5,
            y - 3,
            32,
            y - 9,
            42,
            y - 9,
            69 - x,
            y - 3,
            74 - x,
            y - 4,
            69 - x,
            y,
            x + 5,
            y,
            x,
            y - 4,
          ]);
        }
        for (double x = 24; x < 55; x += 6) {
          line(x, 32, x, 39);
        }
      case _Landmark.heavenTemple:
        for (final (y, w) in [(21.0, 12.0), (31.0, 18.0), (41.0, 24.0)]) {
          outline
            ..moveTo(37 - w, y)
            ..quadraticBezierTo(31, y - 2, 37, y - 9)
            ..quadraticBezierTo(43, y - 2, 37 + w, y)
            ..close();
          for (final side in [-1, 1]) {
            final x = 37 + side * (w - 5);
            line(x, y, x, y + 5);
          }
        }
        circle(37, 9, 2);
        for (double x = 19; x <= 55; x += 6) {
          line(x, 41, x, 50);
        }
        line(11, 50, 63, 50);
      case _Landmark.orientalPearl:
        circle(31, 21, 5);
        circle(31, 39, 9);
        line(31, 6, 31, 16);
        line(29, 26, 29, 30);
        line(33, 26, 33, 30);
        line(22, 39, 40, 39);
        line(24, 45, 17, 54);
        line(38, 45, 45, 54);
        line(31, 48, 31, 54);
        poly([47, 54, 47, 27, 56, 22, 60, 54]);
        line(50, 29, 57, 29);
        line(12, 54, 12, 34);
      case _Landmark.hongKong:
        poly([10, 54, 10, 35, 22, 35, 22, 54, 22, 23, 32, 14, 32, 54]);
        poly([
          32,
          54,
          32,
          8,
          50,
          24,
          50,
          54,
          32,
          39,
          50,
          24,
          32,
          24,
          50,
          40,
          32,
          54,
        ]);
        line(36, 11, 36, 5);
        line(32, 8, 32, 3);
        rect(54, 34, 9, 20);
        for (double x = 15; x < 22; x += 4) {
          line(x, 40, x, 50);
        }
      case _Landmark.marinaBay:
        outline
          ..moveTo(7, 22)
          ..quadraticBezierTo(31, 12, 67, 16)
          ..lineTo(61, 23)
          ..lineTo(12, 27)
          ..close();
        for (double x = 15; x < 55; x += 17) {
          final y = 27 - (x - 15) / 12;
          poly([x, y, x - 3, 54, x + 9, 54, x + 7, y]);
          line(x + 3, y + 4, x + 3, 50);
        }
        line(44, 13, 44, 9);
        line(48, 13, 48, 7);
      case _Landmark.goldenGate:
        for (final x in [21.0, 53.0]) {
          rect(x - 2, 14, 4, 40);
          line(x - 4, 19, x + 4, 19);
          line(x - 4, 25, x + 4, 25);
        }
        outline
          ..moveTo(7, 34)
          ..quadraticBezierTo(18, 27, 21, 14)
          ..quadraticBezierTo(37, 54, 53, 14)
          ..quadraticBezierTo(56, 27, 67, 34);
        line(7, 42, 67, 42);
        for (double x = 9; x < 67; x += 4) {
          final d = (x - 37).abs();
          if (d == 16) continue;
          line(x, d < 16 ? 34 - d * d * 20 / 256 : 14 + (d - 16) * 1.6, x, 42);
        }
      case _Landmark.burj:
        poly([
          22,
          54,
          22,
          45,
          26,
          45,
          26,
          35,
          30,
          35,
          30,
          26,
          34,
          26,
          34,
          17,
          37,
          17,
          37,
          5,
          37,
          17,
          40,
          20,
          40,
          31,
          44,
          31,
          44,
          40,
          48,
          40,
          48,
          49,
          52,
          49,
          52,
          54,
        ]);
        line(37, 18, 37, 54);
        line(31, 39, 31, 54);
        line(42, 35, 42, 54);
        rect(10, 43, 7, 11);
        rect(56, 34, 7, 20);
      case _Landmark.gateway:
        rect(12, 33, 50, 21);
        rect(24, 20, 26, 13);
        for (final x in [17.0, 57.0]) {
          dome(x, 25, 5);
          rect(x - 4, 25, 8, 8);
          arch(x - 3, 54, 6, 10);
        }
        poly([28, 54, 28, 40, 37, 33, 46, 40, 46, 54]);
        for (double x = 28; x <= 47; x += 6) {
          arch(x, 30, 3, 4);
        }
        line(22, 17, 52, 17);
      case _Landmark.pyramids:
        poly([7, 54, 29, 17, 49, 54]);
        poly([29, 17, 24, 54]);
        poly([39, 35, 48, 22, 67, 54]);
        line(48, 22, 44, 44);
        circle(52, 12, 5);
        line(12, 29, 17, 29);
      case _Landmark.sails:
        poly([9, 47, 66, 47, 60, 54, 16, 54, 9, 47]);
        outline
          ..moveTo(15, 47)
          ..quadraticBezierTo(14, 39, 8, 31)
          ..quadraticBezierTo(26, 33, 32, 47)
          ..moveTo(25, 39)
          ..quadraticBezierTo(22, 24, 14, 15)
          ..quadraticBezierTo(38, 20, 44, 47)
          ..moveTo(36, 30)
          ..quadraticBezierTo(43, 15, 59, 12)
          ..quadraticBezierTo(49, 26, 49, 38)
          ..moveTo(42, 47)
          ..quadraticBezierTo(49, 30, 65, 29)
          ..lineTo(59, 47);
        line(19, 20, 36, 46);
        line(42, 37, 54, 18);
    }
  }

  @override
  bool shouldRepaint(_LandmarkPainter oldDelegate) =>
      oldDelegate.landmark != landmark || oldDelegate.color != color;
}

// Write one outline into either Flutter's Path or an SVG path. No image
// conversion, asynchronous decoding or second copy of the artwork is needed.
class _Pen {
  _Pen.canvas(this.path) : svg = null;
  _Pen.svg(this.svg) : path = null;
  final Path? path;
  final StringBuffer? svg;

  void moveTo(double x, double y) {
    path?.moveTo(x, y);
    svg?.write('M$x $y');
  }

  void lineTo(double x, double y) {
    path?.lineTo(x, y);
    svg?.write('L$x $y');
  }

  void relativeLineTo(double x, double y) {
    path?.relativeLineTo(x, y);
    svg?.write('l$x $y');
  }

  void quadraticBezierTo(double x, double y, double a, double b) {
    path?.quadraticBezierTo(x, y, a, b);
    svg?.write('Q$x $y $a $b');
  }

  void cubicTo(double x, double y, double a, double b, double u, double v) {
    path?.cubicTo(x, y, a, b, u, v);
    svg?.write('C$x $y $a $b $u $v');
  }

  void relativeCubicTo(
    double x,
    double y,
    double a,
    double b,
    double u,
    double v,
  ) {
    path?.relativeCubicTo(x, y, a, b, u, v);
    svg?.write('c$x $y $a $b $u $v');
  }

  void close() {
    path?.close();
    svg?.write('Z');
  }

  void rect(double x, double y, double w, double h) {
    path?.addRect(Rect.fromLTWH(x, y, w, h));
    svg?.write('M$x ${y}h${w}v${h}h${-w}Z');
  }

  void circle(double x, double y, double r) {
    path?.addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
    svg?.write(
      'M${x - r} ${y}a$r $r 0 1 0 ${2 * r} 0a$r $r 0 1 0 ${-2 * r} 0Z',
    );
  }
}
