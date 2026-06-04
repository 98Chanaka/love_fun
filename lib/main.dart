import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const LoveCalculatorApp());
}

class LoveCalculatorApp extends StatelessWidget {
  const LoveCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Love Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const LoveCalculatorScreen(),
    );
  }
}

class LoveCalculatorScreen extends StatefulWidget {
  const LoveCalculatorScreen({super.key});

  @override
  State<LoveCalculatorScreen> createState() => _LoveCalculatorScreenState();
}

class _LoveCalculatorScreenState extends State<LoveCalculatorScreen>
    with TickerProviderStateMixin {
  final TextEditingController _name1Controller = TextEditingController();
  final TextEditingController _name2Controller = TextEditingController();

  int? _loveScore;
  String _name1 = '';
  String _name2 = '';
  bool _showResult = false;
  String _errorMsg = '';

  late AnimationController _barController;
  late Animation<double> _barAnimation;
  late AnimationController _heartController;
  late Animation<double> _heartScale;
  late AnimationController _floatController;
  late Animation<double> _floatAnim;
  late AnimationController _resultController;
  late Animation<double> _resultFade;

  @override
  void initState() {
    super.initState();

    _barController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400));
    _barAnimation =
        CurvedAnimation(parent: _barController, curve: Curves.easeOutCubic);

    _heartController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _heartScale = Tween<double>(begin: 1.0, end: 1.12).animate(
        CurvedAnimation(parent: _heartController, curve: Curves.easeInOut));

    _floatController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2800))
      ..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: -8, end: 8).animate(
        CurvedAnimation(parent: _floatController, curve: Curves.easeInOut));

    _resultController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _resultFade =
        CurvedAnimation(parent: _resultController, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _barController.dispose();
    _heartController.dispose();
    _floatController.dispose();
    _resultController.dispose();
    _name1Controller.dispose();
    _name2Controller.dispose();
    super.dispose();
  }

  // FIXED: Symmetric love calculation - same result regardless of name order
  int _calculateLove(String name1, String name2) {
    // Sort names alphabetically to ensure symmetry
    List<String> sortedNames = [name1.toLowerCase().trim(), name2.toLowerCase().trim()];
    sortedNames.sort();
    
    final firstName = sortedNames[0];
    final secondName = sortedNames[1];
    
    // Method 1: Combined letters frequency
    final combined = (firstName + secondName).replaceAll(' ', '');
    Map<String, int> letterCount = {};
    for (int i = 0; i < combined.length; i++) {
      String letter = combined[i];
      letterCount[letter] = (letterCount[letter] ?? 0) + 1;
    }
    
    // Method 2: Position-based scoring
    int positionScore = 0;
    int maxLength = max(firstName.length, secondName.length);
    for (int i = 0; i < maxLength; i++) {
      if (i < firstName.length && i < secondName.length) {
        // Similar letters at same position give bonus
        if (firstName[i] == secondName[i]) {
          positionScore += 5;
        }
        // Vowel matching bonus
        if (_isVowel(firstName[i]) && _isVowel(secondName[i])) {
          positionScore += 3;
        }
      }
    }
    
    // Method 3: Common letters bonus
    Set<String> letters1 = firstName.split('').toSet();
    Set<String> letters2 = secondName.split('').toSet();
    int commonLetters = letters1.intersection(letters2).length;
    
    // Method 4: Length harmony
    int lengthDiff = (firstName.length - secondName.length).abs();
    int lengthBonus = (10 - lengthDiff).clamp(0, 10);
    
    // Method 5: Special pairs (soulmate detection)
    int specialBonus = 0;
    String pairKey = "${firstName}_$secondName";
    Map<String, int> specialPairs = {
      'chanaka_jayani': 15,
      'jayani_chanaka': 15, // Works both ways
      'romeo_juliet': 20,
      'john_jane': 10,
    };
    
    if (specialPairs.containsKey(pairKey)) {
      specialBonus = specialPairs[pairKey]!;
    }
    
    // Calculate total score (base 50 + bonuses)
    int totalScore = 30 + 
        (letterCount.length * 2).clamp(0, 20) +
        (positionScore).clamp(0, 25) +
        (commonLetters * 3).clamp(0, 15) +
        lengthBonus +
        specialBonus;
    
    // Ensure score is between 20 and 100
    return totalScore.clamp(20, 100);
  }
  
  bool _isVowel(String char) {
    return 'aeiou'.contains(char);
  }

  Map<String, dynamic> _getVerdict(int score) {
    if (score >= 90) {
      return {
        'text': 'Soulmates Forever! 🌟',
        'sub': 'A match made in heaven',
        'color': const Color(0xFFFF1744),
        'hearts': 5,
      };
    }
    if (score >= 75) {
      return {
        'text': 'Perfect Match! 💑',
        'sub': 'Wonderful chemistry between you',
        'color': const Color(0xFFFF4081),
        'hearts': 4,
      };
    }
    if (score >= 60) {
      return {
        'text': 'Great Couple! 💕',
        'sub': 'You two make a lovely pair',
        'color': const Color(0xFFFF6090),
        'hearts': 3,
      };
    }
    if (score >= 45) {
      return {
        'text': 'Good Connection 💗',
        'sub': 'Love can definitely grow here',
        'color': const Color(0xFFFF80AB),
        'hearts': 2,
      };
    }
    if (score >= 30) {
      return {
        'text': 'Growing Together 🌱',
        'sub': 'Opposites attract — give it a chance!',
        'color': const Color(0xFFFFB3C6),
        'hearts': 1,
      };
    }
    return {
      'text': 'Just Getting Started 🌹',
      'sub': 'Take time to know each other better',
      'color': const Color(0xFFFFB3C6),
      'hearts': 1,
    };
  }

  void _calculate() {
    final n1 = _name1Controller.text.trim();
    final n2 = _name2Controller.text.trim();
    
    if (n1.isEmpty || n2.isEmpty) {
      setState(() => _errorMsg = 'Please enter both names 💕');
      return;
    }
    
    FocusScope.of(context).unfocus();
    
    // Calculate score (now symmetric!)
    final score = _calculateLove(n1, n2);
    
    setState(() {
      _errorMsg = '';
      _loveScore = score;
      _name1 = n1;
      _name2 = n2;
      _showResult = true;
    });
    
    _barController.forward(from: 0);
    _resultController.forward(from: 0);
  }

  void _reset() {
    setState(() {
      _showResult = false;
      _loveScore = null;
      _name1Controller.clear();
      _name2Controller.clear();
      _errorMsg = '';
    });
    _resultController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0D0010),
              Color(0xFF2D0020),
              Color(0xFF5C0035),
              Color(0xFF8B0050),
              Color(0xFFB5004A),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Floating particles background
            ...List.generate(20, (i) => _FloatingParticle(index: i)),

            SafeArea(
              child: _showResult
                  ? _buildResultView(size)
                  : _buildInputView(size),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputView(Size size) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: size.height * 0.04),

          // Title
          const Text(
            '💖 Love Calculator',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
              shadows: [
                Shadow(color: Color(0xFFFF1744), blurRadius: 20),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Discover your true compatibility',
            style: TextStyle(fontSize: 14, color: Colors.white54),
          ),

          SizedBox(height: size.height * 0.03),

          // 3D Heart
          AnimatedBuilder(
            animation: Listenable.merge([_floatController, _heartController]),
            builder: (_, __) => Transform.translate(
              offset: Offset(0, _floatAnim.value),
              child: ScaleTransition(
                scale: _heartScale,
                child: _Heart3D(size: size.width * 0.62),
              ),
            ),
          ),

          SizedBox(height: size.height * 0.035),

          // Input card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.18)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF1744).withOpacity(0.15),
                    blurRadius: 30,
                    spreadRadius: 2,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildNameField(
                    controller: _name1Controller,
                    label: 'First Name',
                    hint: 'Enter first person\'s name...',
                    icon: Icons.favorite_outline,
                  ),
                  const SizedBox(height: 8),
                  const Text('💞', style: TextStyle(fontSize: 22)),
                  const SizedBox(height: 8),
                  _buildNameField(
                    controller: _name2Controller,
                    label: 'Second Name',
                    hint: 'Enter second person\'s name...',
                    icon: Icons.favorite_outline,
                  ),
                  if (_errorMsg.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(_errorMsg,
                        style: const TextStyle(
                            color: Color(0xFFFFB3C6), fontSize: 13)),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _calculate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE91E8C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 8,
                        shadowColor:
                            const Color(0xFFE91E8C).withOpacity(0.5),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.favorite, size: 20),
                          SizedBox(width: 8),
                          Text('Calculate Love',
                              style: TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildResultView(Size size) {
    final verdict = _getVerdict(_loveScore!);
    return FadeTransition(
      opacity: _resultFade,
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: size.height * 0.03),

            // Back button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: _reset,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border:
                          Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_back_ios_new,
                            color: Colors.white70, size: 14),
                        SizedBox(width: 4),
                        Text('Try Again',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: size.height * 0.02),

            // Names
            Text(
              '$_name1  💕  $_name2',
              style: const TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: size.height * 0.025),

            // Big 3D heart with score inside
            AnimatedBuilder(
              animation:
                  Listenable.merge([_floatController, _heartController]),
              builder: (_, __) => Transform.translate(
                offset: Offset(0, _floatAnim.value * 0.5),
                child: ScaleTransition(
                  scale: _heartScale,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _Heart3D(size: size.width * 0.68),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$_loveScore%',
                            style: const TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              shadows: [
                                Shadow(
                                    color: Colors.black45, blurRadius: 8),
                              ],
                            ),
                          ),
                          const Text(
                            'LOVE',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                              letterSpacing: 4,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: size.height * 0.025),

            // Verdict text
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  Text(
                    verdict['text'],
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: verdict['color'],
                      shadows: [
                        Shadow(
                            color: (verdict['color'] as Color)
                                .withOpacity(0.6),
                            blurRadius: 16),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    verdict['sub'],
                    style: const TextStyle(
                        fontSize: 15, color: Colors.white60, height: 1.4),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            SizedBox(height: size.height * 0.03),

            // Hearts row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    Icons.favorite,
                    size: 28,
                    color: i < (verdict['hearts'] as int)
                        ? const Color(0xFFFF1744)
                        : Colors.white.withOpacity(0.2),
                  ),
                ),
              ),
            ),

            SizedBox(height: size.height * 0.03),

            // Animated progress bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Love Meter',
                          style:
                              TextStyle(color: Colors.white60, fontSize: 13)),
                      Text('$_loveScore%',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: AnimatedBuilder(
                      animation: _barAnimation,
                      builder: (_, __) => FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor:
                            _barAnimation.value * (_loveScore! / 100),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [
                              Color(0xFFFF1744),
                              Color(0xFFFF6D00),
                              Color(0xFFFF80AB),
                            ]),
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    const Color(0xFFFF1744).withOpacity(0.6),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: size.height * 0.04),
          ],
        ),
      ),
    );
  }

  Widget _buildNameField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                color: Colors.white60,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white30, fontSize: 14),
            prefixIcon: Icon(icon, color: const Color(0xFFFF80AB), size: 20),
            filled: true,
            fillColor: Colors.white.withOpacity(0.08),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  BorderSide(color: Colors.white.withOpacity(0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  BorderSide(color: Colors.white.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: Color(0xFFFF80AB), width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          ),
        ),
      ],
    );
  }
}

// 3D Red Heart widget drawn with CustomPainter
class _Heart3D extends StatelessWidget {
  final double size;
  const _Heart3D({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _Heart3DPainter()),
    );
  }
}

class _Heart3DPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    Path heartPath(double ox, double oy, double scale) {
      final path = Path();
      path.moveTo(ox + w * 0.5 * scale, oy + h * 0.35 * scale);
      path.cubicTo(
        ox + w * 0.5 * scale, oy + h * 0.26 * scale,
        ox + w * 0.37 * scale, oy + h * 0.18 * scale,
        ox + w * 0.25 * scale, oy + h * 0.18 * scale,
      );
      path.cubicTo(
        ox + w * 0.06 * scale, oy + h * 0.18 * scale,
        ox + w * 0.06 * scale, oy + h * 0.44 * scale,
        ox + w * 0.06 * scale, oy + h * 0.44 * scale,
      );
      path.cubicTo(
        ox + w * 0.06 * scale, oy + h * 0.60 * scale,
        ox + w * 0.25 * scale, oy + h * 0.74 * scale,
        ox + w * 0.5 * scale, oy + h * 0.88 * scale,
      );
      path.cubicTo(
        ox + w * 0.75 * scale, oy + h * 0.74 * scale,
        ox + w * 0.94 * scale, oy + h * 0.60 * scale,
        ox + w * 0.94 * scale, oy + h * 0.44 * scale,
      );
      path.cubicTo(
        ox + w * 0.94 * scale, oy + h * 0.44 * scale,
        ox + w * 0.94 * scale, oy + h * 0.18 * scale,
        ox + w * 0.75 * scale, oy + h * 0.18 * scale,
      );
      path.cubicTo(
        ox + w * 0.63 * scale, oy + h * 0.18 * scale,
        ox + w * 0.5 * scale, oy + h * 0.26 * scale,
        ox + w * 0.5 * scale, oy + h * 0.35 * scale,
      );
      path.close();
      return path;
    }

    // Shadow / depth layer
    final shadowPaint = Paint()
      ..color = const Color(0xFF5C0020).withOpacity(0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawPath(heartPath(w * 0.04, h * 0.06, 1.0), shadowPaint);

    // Dark bottom face (3D illusion)
    final darkPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF8B0000),
          const Color(0xFF4A0000),
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.4, w, h * 0.6));
    canvas.drawPath(heartPath(0, h * 0.05, 1.0), darkPaint);

    // Main face gradient (bright red 3D)
    final mainPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment(- 0.6, -0.8),
        end: Alignment(0.8, 0.9),
        colors: [
          Color(0xFFFF6680),
          Color(0xFFFF1744),
          Color(0xFFCC0020),
          Color(0xFF8B0000),
        ],
        stops: [0.0, 0.3, 0.65, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(heartPath(0, 0, 1.0), mainPaint);

    // Top-left specular highlight
    final highlightPath = Path();
    highlightPath.moveTo(w * 0.28, h * 0.20);
    highlightPath.cubicTo(
      w * 0.22, h * 0.18,
      w * 0.14, h * 0.22,
      w * 0.13, h * 0.32,
    );
    highlightPath.cubicTo(
      w * 0.12, h * 0.40,
      w * 0.18, h * 0.45,
      w * 0.24, h * 0.42,
    );
    highlightPath.cubicTo(
      w * 0.30, h * 0.38,
      w * 0.34, h * 0.28,
      w * 0.28, h * 0.20,
    );
    final highlightPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.4),
        radius: 0.5,
        colors: [
          Colors.white.withOpacity(0.75),
          Colors.white.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(highlightPath, highlightPaint);

    // Small top shine dot
    final shinePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.9),
          Colors.white.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(w * 0.18, h * 0.18, w * 0.22, h * 0.22));
    canvas.drawOval(
        Rect.fromLTWH(w * 0.18, h * 0.19, w * 0.18, h * 0.12), shinePaint);

    // Right side small highlight
    final shine2Paint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.35),
          Colors.white.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(w * 0.60, h * 0.18, w * 0.20, h * 0.18));
    canvas.drawOval(
        Rect.fromLTWH(w * 0.62, h * 0.20, w * 0.14, h * 0.10), shine2Paint);

    // Bottom rim highlight (for 3D pop)
    final rimPath = Path();
    rimPath.moveTo(w * 0.18, h * 0.78);
    rimPath.cubicTo(
        w * 0.35, h * 0.88, w * 0.65, h * 0.88, w * 0.82, h * 0.78);
    final rimPaint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawPath(rimPath, rimPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Floating heart particle
class _FloatingParticle extends StatefulWidget {
  final int index;
  const _FloatingParticle({required this.index});

  @override
  State<_FloatingParticle> createState() => _FloatingParticleState();
}

class _FloatingParticleState extends State<_FloatingParticle>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late double _left;
  late double _size;
  late double _delay;

  @override
  void initState() {
    super.initState();
    final rng = Random(widget.index * 73 + 11);
    _left = rng.nextDouble();
    _size = 8 + rng.nextDouble() * 14;
    _delay = rng.nextDouble() * 6;
    final duration = 6000 + rng.nextInt(6000);
    _ctrl = AnimationController(
        vsync: this, duration: Duration(milliseconds: duration))
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final t = (_ctrl.value + _delay / 12) % 1.0;
        final y = size.height * (1.0 - t);
        final opacity = (t < 0.1
                ? t / 0.1
                : t > 0.85
                    ? (1.0 - t) / 0.15
                    : 1.0) *
            0.25;
        return Positioned(
          left: _left * size.width,
          top: y,
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Icon(
              Icons.favorite,
              size: _size,
              color: const Color(0xFFFF1744),
            ),
          ),
        );
      },
    );
  }
}