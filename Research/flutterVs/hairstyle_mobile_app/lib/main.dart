import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const GlowArApp());
}

// ---------------------------------------------------------------------------
// GLOBAL CONFIGURATION & THEME
// ---------------------------------------------------------------------------
class AppConfig {
  // Configurable backend URL.
  // Over USB with 'adb reverse tcp:8000 tcp:8000': use http://127.0.0.1:8000
  // Over local Wi-Fi: use http://<PC-LOCAL-IP>:8000 (e.g., http://192.168.1.x:8000)
  // For Android Studio Emulator only: use http://10.0.2.2:8000
  static String backendUrl = 'http://127.0.0.1:8000';
}

class GlowArApp extends StatelessWidget {
  const GlowArApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GLOW AR - Bridal & Event Styling',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6B2D8C),
          primary: const Color(0xFF6B2D8C),
          secondary: const Color(0xFFD4AF37),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF9F7FC),
        fontFamily: 'Roboto',
      ),
      home: const WelcomeSplashScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// DATA MODELS
// ---------------------------------------------------------------------------
class HairstyleItem {
  final String id;
  final String name;
  final String category;
  final String culturalArchetype;
  final String minHairLength;
  final String recommendationType;
  final String imageUrl;
  final String description;

  HairstyleItem({
    required this.id,
    required this.name,
    required this.category,
    required this.culturalArchetype,
    required this.minHairLength,
    required this.recommendationType,
    required this.imageUrl,
    required this.description,
  });

  factory HairstyleItem.fromJson(Map<String, dynamic> json) {
    return HairstyleItem(
      id: json['Hairstyle_ID'] ?? '',
      name: json['Hairstyle_Name'] ?? '',
      category: json['Category'] ?? '',
      culturalArchetype: json['Cultural_Archetype'] ?? '',
      minHairLength: json['Min_Hair_Length'] ?? '',
      recommendationType: json['Recommendation_Type'] ?? '',
      imageUrl: json['Image_URL'] ?? '',
      description: json['Description'] ?? '',
    );
  }
}

// ---------------------------------------------------------------------------
// SCREEN 1: LUXURY WELCOME SCREEN ("GLOW AR")
// ---------------------------------------------------------------------------
class WelcomeSplashScreen extends StatelessWidget {
  const WelcomeSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2C1338),
              Color(0xFF4A1A5E),
              Color(0xFF1B0B24),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top Settings bar (Allows changing IP during viva on mobile device)
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.settings, color: Colors.white70),
                    tooltip: 'Backend Server Configuration',
                    onPressed: () => _showServerConfigDialog(context),
                  ),
                ),

                // Brand Emblem and Title
                Column(
                  children: [
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF3E5AB), Color(0xFFD4AF37)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFD4AF37).withValues(alpha: 0.4),
                            blurRadius: 30,
                            spreadRadius: 6,
                          )
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.face_retouching_natural,
                          size: 58,
                          color: Color(0xFF3B154A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'GLOW AR',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4.0,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFD4AF37), width: 1),
                      ),
                      child: const Text(
                        'AI BRIDAL & EVENT STYLING SUITE',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                          color: Color(0xFFF3E5AB),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Multi-Criteria Cosmetology Engine &\nHierarchical Hairstyle Recommender',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),

                // Bottom Call to Action
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: const Color(0xFF2C1338),
                          elevation: 6,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const DashboardScreen()),
                          );
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'ENTER STUDIO',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            SizedBox(width: 10),
                            Icon(Icons.arrow_forward_rounded),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Final Year Research Component • 94.88% Model Fidelity',
                      style: TextStyle(fontSize: 11, color: Colors.white38),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showServerConfigDialog(BuildContext context) {
    final controller = TextEditingController(text: AppConfig.backendUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backend Server URL'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Set the IP address of the machine running the FastAPI backend (main.py):',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Server URL',
                hintText: 'e.g. http://192.168.1.100:8000',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              AppConfig.backendUrl = controller.text.trim();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Server URL updated: ${AppConfig.backendUrl}')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SCREEN 2: DASHBOARD SCREEN
// ---------------------------------------------------------------------------
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'GLOW AR Studio',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0),
        ),
        backgroundColor: const Color(0xFF3B154A),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'System Info',
            onPressed: () => _showSystemInfoModal(context),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B154A), Color(0xFF6B2D8C)],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3B154A).withValues(alpha: 0.25),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Color(0xFFD4AF37),
                    child: Icon(Icons.person, size: 32, color: Color(0xFF3B154A)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome, Stylist / Client',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Bridal Consultation & Facial Geometry Portal',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Start New Consultation Action Banner
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ServiceSelectionScreen()),
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFD4AF37), Color(0xFFE5C158)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add_circle, color: Color(0xFF3B154A), size: 36),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '+ Start New Consultation',
                            style: TextStyle(
                              color: Color(0xFF3B154A),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Launch step-by-step styling pipeline',
                            style: TextStyle(color: Color(0xFF5B3403), fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, color: Color(0xFF3B154A), size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Research Component Status Badge
            const Text(
              'Research Component Metrics',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildMetricCard('ML Model Accuracy', '94.88%', Icons.analytics, Colors.green),
                const SizedBox(width: 12),
                _buildMetricCard('Catalog Hairstyles', '200 Styles', Icons.brush, Colors.purple),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildMetricCard('Hold-out Scenarios', '1000 Cases', Icons.dataset, Colors.blue),
                const SizedBox(width: 12),
                _buildMetricCard('Panel Benchmark', '> 80% (PASS)', Icons.verified, Colors.amber.shade800),
              ],
            ),
            const SizedBox(height: 28),

            // Recent Consultations Mock History
            const Text(
              'Recent Saved Looks',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildRecentLookTile(
              'Kandyan Bridal Chignon Look',
              'Saree • High Closed • Oval Face',
              'HS_001 • Bun / Updo',
              '125.0 pts',
            ),
            _buildRecentLookTile(
              'Festive Reception Half-Updo',
              'Evening Dress • V-Neck • Wavy',
              'HS_094 • Half-Updo',
              '115.0 pts',
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                Icon(icon, size: 18, color: color),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildRecentLookTile(String title, String subtitle, String tag, String score) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF6B2D8C).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.style, color: Color(0xFF6B2D8C)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                score,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green.shade800),
              ),
            ),
            const SizedBox(height: 2),
            Text(tag, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  void _showSystemInfoModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Research Architecture',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              '• Component 1: Face Analytics (Member 1 - simulated in consultation)\n'
              '• Component 2: Hairstyle Recommendation Engine (Active Component)\n'
              '• Component 3: Makeup Procedure (Member 3 - integrated in pipeline)\n'
              '• Component 4: AR Head Try-on Pipeline (Snapchat lens selector)',
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Active Backend: ${AppConfig.backendUrl}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SCREEN 3: SERVICE SELECTION (HAIRSTYLE VS MAKEUP)
// ---------------------------------------------------------------------------
class ServiceSelectionScreen extends StatelessWidget {
  const ServiceSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Styling Service'),
        backgroundColor: const Color(0xFF3B154A),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Choose Your Experience',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Proceed to individual research component consultation',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 32),

            // BUTTON 1: HAIRSTYLE RECOMMENDATION (ACTIVE)
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MultiStepConsultationScreen()),
                );
              },
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B154A), Color(0xFF6B2D8C)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6B2D8C).withValues(alpha: 0.35),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4AF37),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.content_cut, size: 36, color: Color(0xFF3B154A)),
                    ),
                    const SizedBox(width: 18),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Hairstyle Recommender',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Hierarchical ML & Cosmetology Engine (Active Component)',
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // BUTTON 2: MAKEUP RECOMMENDATION (OTHER MEMBER'S COMPONENT)
            InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Makeup Recommendation is currently under integration by Team Member 3.',
                    ),
                    duration: Duration(seconds: 3),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.pink.shade50,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.brush, size: 36, color: Colors.pink.shade400),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Makeup Recommendation',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'Integration',
                                  style: TextStyle(fontSize: 10, color: Colors.black54),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Skin tone & undertone beauty pipeline (Member 3 component)',
                            style: TextStyle(color: Colors.black54, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.lock_outline, color: Colors.grey, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SCREEN 4: STEP-BY-STEP CONSULTATION FLOW
// Step 1: Face Features (Simulating Component 1)
// Step 2: Age Category & Client Profile
// Step 3: User Preferences
// Step 4: Hair Physical Attributes
// Step 5: Dress & Occasion Attributes
// ---------------------------------------------------------------------------
class MultiStepConsultationScreen extends StatefulWidget {
  const MultiStepConsultationScreen({super.key});

  @override
  State<MultiStepConsultationScreen> createState() => _MultiStepConsultationScreenState();
}

class _MultiStepConsultationScreenState extends State<MultiStepConsultationScreen> {
  int currentStep = 0;
  bool isLoading = false;
  String? errorMessage;

  // Cascading Dependent Map: Dress Type -> Allowed Subtypes
  final Map<String, List<String>> dressSubtypeMap = {
    'Saree': ['Kandyan Style', 'Indian Pleated', 'Modern Open Pallu'],
    'Dress': ['Long Tight', 'Long Loose', 'Midi Tight', 'Midi Loose', 'Short Tight', 'Short Loose'],
    'Suit': ['Blazer + Trouser', 'Blazer + Skirt'],
    'Blouse + Trouser': [
      'Short Top Tight + Trouser',
      'Short Top Loose + Trouser',
      'Normal Top Tight + Trouser',
      'Normal Top Loose + Trouser',
      'Long Top Tight + Trouser',
      'Long Top Loose + Trouser',
    ],
    'Blouse + Skirt': [
      'Short Top Tight + Skirt',
      'Short Top Loose + Skirt',
      'Normal Top Tight + Skirt',
      'Normal Top Loose + Skirt',
      'Long Top Tight + Skirt',
      'Long Top Loose + Skirt',
    ],
  };

  // State Variables
  // 1. Face Features (Bridging Member 1 Face Analytics)
  String faceShape = 'Oval';
  String faceRatio = 'Balanced';
  String foreheadWidth = 'Medium';
  String earsProminence = 'Flush(Normal)';

  // 2. Age & Profile
  String ageCategory = '25-40';
  String backPreference = 'Show Back';

  // 3. User Preferences
  String userPreference = 'Half-Updo';

  // 4. Hair Attributes
  String hairType = 'Wavy';
  String hairLength = 'Waist Length';
  String hairThickness = 'Soft Mid Thick';

  // 5. Dress Attributes
  String dressCode = 'Formal';
  String dressType = 'Saree';
  late String dressSubtype;
  String dressNeckline = 'High Closed';

  @override
  void initState() {
    super.initState();
    dressSubtype = dressSubtypeMap[dressType]!.first;
  }

  Future<void> _submitConsultation() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final payload = {
      "Face_shape": faceShape,
      "Face_Ratio": faceRatio,
      "Forehead_Width": foreheadWidth,
      "Ears_Prominence": earsProminence,
      "Hair_Type": hairType,
      "Hair_Length": hairLength,
      "Hair_Thickness": hairThickness,
      "Dress_Code": dressCode,
      "Dress_Type": dressType,
      "Dress_Subtype": dressSubtype,
      "Dress_Neckline": dressNeckline,
      "Age_Category": ageCategory,
      "User_Preferences": userPreference,
      "Back_Preference": backPreference,
    };

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.backendUrl}/recommend'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      ).timeout(
        const Duration(seconds: 12),
        onTimeout: () {
          throw Exception(
            'Connection timed out after 12s.\n'
            '• If on USB cable: run "adb reverse tcp:8000 tcp:8000"\n'
            '• If on Wi-Fi: set Server URL to your PC IP (e.g. http://172.20.10.2:8000) in Settings ⚙️',
          );
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> dataList = responseData['data'];
        final recommendations = dataList.map((e) => HairstyleItem.fromJson(e)).toList();

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ArRecommendationResultsScreen(
              recommendations: recommendations,
              clientSummary: '$faceShape Face • $hairLength • $dressType',
            ),
          ),
        );
      } else {
        setState(() {
          errorMessage = 'Server error (${response.statusCode}): ${response.body}';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to connect to backend (${AppConfig.backendUrl}): $e\n'
            'Ensure FastAPI backend is running via uvicorn.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bridal Consultation'),
        backgroundColor: const Color(0xFF3B154A),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Step Progress Indicator
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _getStepTitle(currentStep),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    Text(
                      'Step ${currentStep + 1} of 5',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (currentStep + 1) / 5,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const TooltipThemeData().showDuration == null
                      ? const AlwaysStoppedAnimation(Color(0xFF6B2D8C))
                      : null,
                ),
              ],
            ),
          ),

          if (errorMessage != null)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(errorMessage!, style: TextStyle(color: Colors.red.shade900)),
            ),

          // Main Step Form Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildCurrentStepContent(),
            ),
          ),

          // Bottom Navigation Buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Row(
              children: [
                if (currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isLoading ? null : () => setState(() => currentStep--),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                if (currentStep > 0) const SizedBox(width: 14),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            if (currentStep < 4) {
                              setState(() => currentStep++);
                            } else {
                              _submitConsultation();
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6B2D8C),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            currentStep == 4 ? 'Generate 4 Hairstyles' : 'Continue',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getStepTitle(int step) {
    switch (step) {
      case 0:
        return '1. Face Geometry & Analytics';
      case 1:
        return '2. Age & Back Preference';
      case 2:
        return '3. User Style Preferences';
      case 3:
        return '4. Hair Physical Attributes';
      case 4:
        return '5. Attire & Occasion Style';
      default:
        return '';
    }
  }

  Widget _buildCurrentStepContent() {
    switch (currentStep) {
      case 0:
        return _buildFaceGeometryStep();
      case 1:
        return _buildAgeAndBackStep();
      case 2:
        return _buildPreferencesStep();
      case 3:
        return _buildHairAttributesStep();
      case 4:
        return _buildDressAttributesStep();
      default:
        return const SizedBox();
    }
  }

  // STEP 1: FACE GEOMETRY (MEMBER 1 FACE SCAN INTEGRATION POINT)
  Widget _buildFaceGeometryStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Simulated Camera / Face Analytics Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF3B154A).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF3B154A).withValues(alpha: 0.15)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B154A),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Face Feature Scanner (Mock)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Bridges facial geometry inputs from Component 1 to our model.',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _buildDropdown(
          'Face Shape',
          faceShape,
          ['Oval', 'Round', 'Square', 'Heart', 'Diamond', 'Oblong'],
          (val) => setState(() => faceShape = val!),
        ),
        _buildDropdown(
          'Face Ratio',
          faceRatio,
          ['Balanced', 'Short / Wide', 'Long / Narrow'],
          (val) => setState(() => faceRatio = val!),
        ),
        _buildDropdown(
          'Forehead Width',
          foreheadWidth,
          ['Medium', 'Wide', 'Narrow'],
          (val) => setState(() => foreheadWidth = val!),
        ),
        _buildDropdown(
          'Ears Prominence',
          earsProminence,
          ['Flush(Normal)', 'Prominent / Protruding'],
          (val) => setState(() => earsProminence = val!),
        ),
      ],
    );
  }

  // STEP 2: AGE & BACK COVERAGE
  Widget _buildAgeAndBackStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Client Profile & Silhouette',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Determines age appropriateness and back coverage alignment.',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 20),
        _buildDropdown(
          'Age Category',
          ageCategory,
          ['15-25', '25-40', '40-65', '65+'],
          (val) => setState(() => ageCategory = val!),
        ),
        _buildDropdown(
          'Back Coverage Preference',
          backPreference,
          ['Show Back', 'Cover Back', 'Neutral'],
          (val) => setState(() => backPreference = val!),
        ),
      ],
    );
  }

  // STEP 3: USER PREFERENCES
  Widget _buildPreferencesStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Hairstyle Category Preference',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Our AI engine blends this preference with expert cosmetology rules.',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 20),
        _buildDropdown(
          'Client Preferred Hairstyle Category',
          userPreference,
          [
            'Half-Updo',
            'Bun / Updo',
            'Loose / Open Hair',
            'Braided Style',
            'Ponytail',
            'No Preference / Any',
          ],
          (val) => setState(() => userPreference = val!),
        ),
      ],
    );
  }

  // STEP 4: HAIR PHYSICAL ATTRIBUTES
  Widget _buildHairAttributesStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Physical Hair Feasibility Factors',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Prevents recommending physically infeasible styles (length/thickness constraints).',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 20),
        _buildDropdown(
          'Hair Type (Texture)',
          hairType,
          ['Wavy', 'Straight', 'Curly', 'Coily'],
          (val) => setState(() => hairType = val!),
        ),
        _buildDropdown(
          'Hair Length',
          hairLength,
          [
            'Shortest - Gents Type',
            'Ear Length',
            'Shoulder Length',
            'Back Length',
            'Between Back and Waist',
            'Waist Length',
            'More Than Back Length',
            'Butt Length',
          ],
          (val) => setState(() => hairLength = val!),
        ),
        _buildDropdown(
          'Hair Thickness (Density)',
          hairThickness,
          ['Low Volume / Fine', 'Soft Mid Thick', 'Hard Max Thick'],
          (val) => setState(() => hairThickness = val!),
        ),
      ],
    );
  }

  // STEP 5: DRESS & ATTIRE
  Widget _buildDressAttributesStep() {
    final List<String> currentSubtypes = dressSubtypeMap[dressType]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Attire & Neckline Harmonization',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Harmonizes hairstyle silhouette with attire and neckline cuts.',
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 20),
        _buildDropdown(
          'Dress Code',
          dressCode,
          ['Formal', 'Casual', 'Party'],
          (val) => setState(() => dressCode = val!),
        ),
        _buildDropdown(
          'Dress Type',
          dressType,
          ['Saree', 'Dress', 'Suit', 'Blouse + Trouser', 'Blouse + Skirt'],
          (val) {
            setState(() {
              dressType = val!;
              dressSubtype = dressSubtypeMap[dressType]!.first;
            });
          },
        ),
        _buildDropdown(
          'Dress Subtype',
          dressSubtype,
          currentSubtypes,
          (val) => setState(() => dressSubtype = val!),
        ),
        _buildDropdown(
          'Dress Neckline',
          dressNeckline,
          [
            'High Closed',
            'Sweetheart',
            'V-Neck',
            'Off-Shoulder',
            'Boat Neck',
            'Deep V-Neck',
            'Square',
            'Halter',
            'Collared',
            'Scoop',
          ],
          (val) => setState(() => dressNeckline = val!),
        ),
      ],
    );
  }

  Widget _buildDropdown(
    String label,
    String currentValue,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        initialValue: currentValue,
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SCREEN 5: AR TRY-ON PREVIEW & 4 SNAPCHAT-STYLE CIRCULAR SELECTORS
// ---------------------------------------------------------------------------
class ArRecommendationResultsScreen extends StatefulWidget {
  final List<HairstyleItem> recommendations;
  final String clientSummary;

  const ArRecommendationResultsScreen({
    super.key,
    required this.recommendations,
    required this.clientSummary,
  });

  @override
  State<ArRecommendationResultsScreen> createState() => _ArRecommendationResultsScreenState();
}

class _ArRecommendationResultsScreenState extends State<ArRecommendationResultsScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.recommendations.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Recommendations')),
        body: const Center(child: Text('No recommendations returned.')),
      );
    }

    final activeItem = widget.recommendations[selectedIndex];
    final fullImageUrl = '${AppConfig.backendUrl}${activeItem.imageUrl}';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('AR Studio • Try-On'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            tooltip: 'Return to Dashboard',
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const DashboardScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Client Profile Top Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.white.withValues(alpha: 0.08),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.clientSummary,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4AF37),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Option ${selectedIndex + 1} of 4',
                    style: const TextStyle(
                      color: Color(0xFF2C1338),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Central Live Full-Image AR Canvas (Shows FULL image with BoxFit.contain)
          Expanded(
            child: Center(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF141414),
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.network(
                      fullImageUrl,
                      fit: BoxFit.contain, // Guarantee 100% full image is visible
                      alignment: Alignment.center,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(color: Color(0xFFD4AF37)),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image, color: Colors.white38, size: 54),
                              SizedBox(height: 8),
                              Text('Image Preview', style: TextStyle(color: Colors.white38)),
                            ],
                          ),
                        );
                      },
                    ),

                    // Top Floating Badge
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFD4AF37), width: 0.8),
                        ),
                        child: Text(
                          activeItem.recommendationType,
                          style: const TextStyle(
                            color: Color(0xFFF3E5AB),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Hairstyle Meta Info Card
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF22162B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        activeItem.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4AF37),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        activeItem.category,
                        style: const TextStyle(
                          color: Color(0xFF2C1338),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${activeItem.culturalArchetype} • Min Length: ${activeItem.minHairLength}',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                if (activeItem.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    activeItem.description,
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          // SNAPCHAT-STYLE 4 CIRCULAR SELECTOR TRAY
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF160E1C),
            ),
            child: Column(
              children: [
                const Text(
                  'TAP A LENS TO TRY ON',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(widget.recommendations.length, (idx) {
                    final item = widget.recommendations[idx];
                    final isSelected = idx == selectedIndex;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedIndex = idx;
                        });
                      },
                      child: Column(
                        children: [
                          Container(
                            width: isSelected ? 68 : 56,
                            height: isSelected ? 68 : 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: isSelected
                                  ? const LinearGradient(
                                      colors: [Color(0xFFD4AF37), Color(0xFFF3E5AB)],
                                    )
                                  : null,
                              color: isSelected ? null : Colors.grey.shade900,
                              border: Border.all(
                                color: isSelected ? const Color(0xFFD4AF37) : Colors.white24,
                                width: isSelected ? 3 : 1.5,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFFD4AF37).withValues(alpha: 0.5),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(3.0),
                              child: CircleAvatar(
                                backgroundColor: const Color(0xFF2C1338),
                                child: Text(
                                  '#${idx + 1}',
                                  style: TextStyle(
                                    color: isSelected ? const Color(0xFFD4AF37) : Colors.white70,
                                    fontWeight: FontWeight.bold,
                                    fontSize: isSelected ? 16 : 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: 72,
                            child: Text(
                              item.category,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isSelected ? const Color(0xFFD4AF37) : Colors.white60,
                                fontSize: 10,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          // BOTTOM ACTIONS: PROCESS / NEXT COMPONENT & RETURN
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.black,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.dashboard_outlined, size: 18),
                    label: const Text('Dashboard'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const DashboardScreen()),
                        (route) => false,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.auto_fix_high, size: 18),
                    label: const Text('Process to Makeup'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4AF37),
                      foregroundColor: const Color(0xFF2C1338),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      _showMakeupHandoffDialog(context, activeItem.name);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMakeupHandoffDialog(BuildContext context, String hairstyleName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.brush, color: Color(0xFF6B2D8C)),
            SizedBox(width: 10),
            Text('Pipeline Handoff'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selected Hairstyle: "$hairstyleName"',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'This action passes your chosen hairstyle and facial geometry to Team Member 3’s Makeup Recommendation component.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info, size: 20, color: Colors.amber),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ready for final integration testing.',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Stay in Hairstyle Studio'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const DashboardScreen()),
                (route) => false,
              );
            },
            child: const Text('Return to Dashboard'),
          ),
        ],
      ),
    );
  }
}
