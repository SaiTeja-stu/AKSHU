import '../theme/akshu_theme.dart';
import 'package:flutter/material.dart';
import '../services/disguise_service.dart';

class DisguiseScreen extends StatefulWidget {
  const DisguiseScreen({super.key});

  @override
  State<DisguiseScreen> createState() => _DisguiseScreenState();
}

class _DisguiseScreenState extends State<DisguiseScreen> {
  String _currentDisguise = 'default';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentDisguise();
  }

  Future<void> _loadCurrentDisguise() async {
    final cur = await DisguiseService.getCurrentDisguise();
    if (mounted) {
      setState(() {
        _currentDisguise = cur;
        _isLoading = false;
      });
    }
  }

  Future<void> _applyDisguise(String id, String name) async {
    setState(() => _isLoading = true);
    final success = await DisguiseService.setDisguise(id);
    if (mounted) {
      setState(() {
        if (success) _currentDisguise = id;
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("App disguise switched to $name! Check your launcher."),
          backgroundColor: AkshuColors.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AkshuColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Stealth & App Camouflage",
          style: TextStyle(fontWeight: FontWeight.bold, color: AkshuColors.textPrimary, fontSize: 18),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AkshuColors.primary))
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Active Disguise Preview Banner
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161928),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AkshuColors.border),
                    ),
                    child: Row(
                      children: [
                        _buildPlayStoreAppIcon(_currentDisguise),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "CURRENT ACTIVE DISGUISE",
                                style: TextStyle(
                                  color: AkshuColors.secondary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _currentDisguise.toUpperCase(),
                                style: TextStyle(
                                  color: AkshuColors.textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Icon & app label changed on Android home screen",
                                style: TextStyle(color: AkshuColors.textMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    "Google Play 30% Dynamic Mask Profiles",
                    style: TextStyle(
                      color: AkshuColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Select any official platform profile below to stealth-camouflage Akshu:",
                    style: TextStyle(color: AkshuColors.textMuted, fontSize: 13),
                  ),

                  const SizedBox(height: 16),

                  // Play Store Grid of 8 Camouflage Icons
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: DisguiseService.availableDisguises.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 1.15,
                    ),
                    itemBuilder: (context, index) {
                      final item = DisguiseService.availableDisguises[index];
                      final id = item['id']!;
                      final name = item['name']!;
                      final isSelected = _currentDisguise == id;

                      return InkWell(
                        onTap: () => _applyDisguise(id, name),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AkshuColors.primary.withOpacity(0.18)
                                : const Color(0xFF161928),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? AkshuColors.secondary
                                  : AkshuColors.border,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildPlayStoreAppIcon(id),
                              const SizedBox(height: 10),
                              Text(
                                name,
                                style: TextStyle(
                                  color: AkshuColors.textPrimary,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              if (isSelected) ...[
                                const SizedBox(height: 2),
                                Text(
                                  "ACTIVE",
                                  style: TextStyle(
                                    color: AkshuColors.secondary,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  /// Official Google Play Store Dynamic Mask Specifications:
  /// width: 72px, height: 72px, border-radius: 30%, ambient dynamic drop shadow
  Widget _buildPlayStoreAppIcon(String id) {
    const double size = 64.0;
    const double radius = size * 0.30; // 30% Google Play mask corner radius

    BoxDecoration decoration;
    Widget glyph;

    switch (id) {
      case 'instagram':
        // Vivid diagonal blend background
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: const RadialGradient(
            center: Alignment(-0.4, 1.1),
            radius: 1.3,
            colors: [
              Color(0xFFFDF497),
              Color(0xFFFD5949),
              Color(0xFFD6249F),
              Color(0xFF285AE5),
            ],
            stops: [0.0, 0.45, 0.65, 1.0],
          ),
          boxShadow: [
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.1), blurRadius: 5.5, offset: Offset(0, 3.5)),
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.12), blurRadius: 2, offset: Offset(0, 1)),
          ],
        );
        glyph = Icon(Icons.camera_alt, color: AkshuColors.textPrimary, size: 32);
        break;

      case 'facebook':
        // Core Blue #1877F2
        decoration = BoxDecoration(
          color: const Color(0xFF1877F2),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.1), blurRadius: 5.5, offset: Offset(0, 3.5)),
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.12), blurRadius: 2, offset: Offset(0, 1)),
          ],
        );
        glyph = Text(
          "f",
          style: TextStyle(
            color: AkshuColors.textPrimary,
            fontSize: 40,
            fontWeight: FontWeight.w900,
            fontFamily: 'sans-serif',
          ),
        );
        break;

      case 'whatsapp':
        // Bright Green #25D366
        decoration = BoxDecoration(
          color: const Color(0xFF25D366),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.1), blurRadius: 5.5, offset: Offset(0, 3.5)),
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.12), blurRadius: 2, offset: Offset(0, 1)),
          ],
        );
        glyph = Icon(Icons.chat_bubble, color: AkshuColors.textPrimary, size: 32);
        break;

      case 'youtube':
        // Vibrant Red #FF0000
        decoration = BoxDecoration(
          color: const Color(0xFFFF0000),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.1), blurRadius: 5.5, offset: Offset(0, 3.5)),
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.12), blurRadius: 2, offset: Offset(0, 1)),
          ],
        );
        glyph = Icon(Icons.play_arrow, color: AkshuColors.textPrimary, size: 36);
        break;

      case 'snapchat':
        // Yellow #FFFC00 with black symbol
        decoration = BoxDecoration(
          color: const Color(0xFFFFFC00),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.1), blurRadius: 5.5, offset: Offset(0, 3.5)),
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.12), blurRadius: 2, offset: Offset(0, 1)),
          ],
        );
        glyph = Icon(Icons.sentiment_satisfied_alt, color: Colors.black, size: 36);
        break;

      case 'gmail':
        // Flat white base with #e0e0e0 edge boundary definition & red envelope
        decoration = BoxDecoration(
          color: AkshuColors.textPrimary,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFE0E0E0), width: 1.5),
          boxShadow: [
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.1), blurRadius: 5.5, offset: Offset(0, 3.5)),
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.12), blurRadius: 2, offset: Offset(0, 1)),
          ],
        );
        glyph = Icon(Icons.mail, color: Color(0xFFEA4335), size: 34);
        break;

      case 'google':
        // Google Search App icon over flat white
        decoration = BoxDecoration(
          color: AkshuColors.textPrimary,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFE0E0E0), width: 1.5),
          boxShadow: [
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.1), blurRadius: 5.5, offset: Offset(0, 3.5)),
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.12), blurRadius: 2, offset: Offset(0, 1)),
          ],
        );
        glyph = Text(
          "G",
          style: TextStyle(
            color: Color(0xFF4285F4),
            fontSize: 36,
            fontWeight: FontWeight.w900,
          ),
        );
        break;

      case 'linkedin':
        // Platform brand blue #0077B5
        decoration = BoxDecoration(
          color: const Color(0xFF0077B5),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.1), blurRadius: 5.5, offset: Offset(0, 3.5)),
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.12), blurRadius: 2, offset: Offset(0, 1)),
          ],
        );
        glyph = Text(
          "in",
          style: TextStyle(
            color: AkshuColors.textPrimary,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            fontFamily: 'sans-serif',
          ),
        );
        break;

      case 'calculator':
        decoration = BoxDecoration(
          color: const Color(0xFF2D3436),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.1), blurRadius: 5.5, offset: Offset(0, 3.5)),
            BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.12), blurRadius: 2, offset: Offset(0, 1)),
          ],
        );
        glyph = Icon(Icons.calculate, color: Colors.orangeAccent, size: 32);
        break;

      default:
        // Official Futuristic Akshu Icon
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.25), blurRadius: 8, offset: Offset(0, 4)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Image.asset(
              'assets/images/akshu_logo.png',
              fit: BoxFit.cover,
            ),
          ),
        );
    }

    return Container(
      width: size,
      height: size,
      decoration: decoration,
      child: Center(child: glyph),
    );
  }
}
