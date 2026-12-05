import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/speech_service.dart';

class GlowingOrb extends StatefulWidget {
  final bool isListening;
  final VoidCallback onTap;
  final double size;

  const GlowingOrb({
    super.key,
    required this.isListening,
    required this.onTap,
    this.size = 220.0,
  });

  @override
  State<GlowingOrb> createState() => _GlowingOrbState();
}

class _GlowingOrbState extends State<GlowingOrb> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  StreamSubscription<double>? _soundSub;
  double _soundLevel = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _soundSub = SpeechService().soundLevelStream.listen((lvl) {
      if (mounted) {
        setState(() {
          _soundLevel = lvl;
        });
      }
    });
  }

  @override
  void dispose() {
    _soundSub?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final val = _controller.value;
          final basePulse = math.sin(val * 2 * math.pi) * 0.06 + 1.0;
          // React dynamically to speech audio level
          final audioBoost = widget.isListening ? (_soundLevel * 0.28) : 0.0;
          final pulse = basePulse + audioBoost;
          final rot = val * 2 * math.pi;

          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer Diffused Glow (Aceternity UI style aura)
                Container(
                  width: 190 * pulse,
                  height: 190 * pulse,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: widget.isListening
                            ? const Color(0xFFFF7675).withOpacity(0.55 + audioBoost)
                            : const Color(0xFF6C5CE7).withOpacity(0.45),
                        blurRadius: 50 + (audioBoost * 30),
                        spreadRadius: 15 + (audioBoost * 10),
                      ),
                      BoxShadow(
                        color: const Color(0xFF00CEC9).withOpacity(0.35),
                        blurRadius: 40,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                ),

                // Rotating Outer Particle Halo Ring (Three.js celestial style)
                Transform.rotate(
                  angle: rot,
                  child: Container(
                    width: 175 * (widget.isListening ? (1.0 + audioBoost * 0.3) : 1.0),
                    height: 175 * (widget.isListening ? (1.0 + audioBoost * 0.3) : 1.0),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: widget.isListening
                            ? const Color(0xFFFF7675).withOpacity(0.6)
                            : const Color(0xFF00CEC9).withOpacity(0.4),
                        width: 1.8,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 10,
                          left: 80,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF00CEC9),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 20,
                          right: 60,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFFa29bfe),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Counter-Rotating Inner Ring
                Transform.rotate(
                  angle: -rot * 1.5,
                  child: Container(
                    width: 145,
                    height: 145,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF6C5CE7).withOpacity(0.6),
                        width: 2,
                      ),
                    ),
                  ),
                ),

                // Core 3D Iridescent Sphere (Gemini Live / Siri physics)
                Container(
                  width: 120 * pulse,
                  height: 120 * pulse,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-0.35, -0.4),
                      radius: 0.9,
                      colors: widget.isListening
                          ? [
                              const Color(0xFFFF7675),
                              const Color(0xFFD63031),
                              const Color(0xFF2D3436),
                            ]
                          : [
                              const Color(0xFF00CEC9),
                              const Color(0xFF6C5CE7),
                              const Color(0xFF1E1338),
                            ],
                      stops: const [0.1, 0.6, 1.0],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 15,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      widget.isListening ? Icons.graphic_eq : Icons.auto_awesome,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
