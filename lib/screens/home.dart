import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class HomeScreen extends StatelessWidget {
  final List<BarChartGroupData> barData = [
    BarChartGroupData(
      x: 0,
      barRods: [
        BarChartRodData(
          toY: 62,
          color: Colors.teal,
          width: 18,
          borderRadius: BorderRadius.circular(8),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 100,
            color: Colors.teal.shade50,
          ),
        ),
      ],
    ),
    BarChartGroupData(
      x: 1,
      barRods: [
        BarChartRodData(
          toY: 82,
          color: Colors.orangeAccent,
          width: 18,
          borderRadius: BorderRadius.circular(8),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 100,
            color: Colors.orangeAccent.shade100,
          ),
        ),
      ],
    ),
    BarChartGroupData(
      x: 2,
      barRods: [
        BarChartRodData(
          toY: 45,
          color: Colors.deepPurpleAccent,
          width: 18,
          borderRadius: BorderRadius.circular(8),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 100,
            color: Colors.deepPurple.shade100,
          ),
        ),
      ],
    ),
    BarChartGroupData(
      x: 3,
      barRods: [
        BarChartRodData(
          toY: 73,
          color: Colors.blueAccent,
          width: 18,
          borderRadius: BorderRadius.circular(8),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 100,
            color: Colors.blue.shade100,
          ),
        ),
      ],
    ),
  ];

  final List<String> labels = ['Hydration', 'Glow', 'Eye ', 'Pore'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF8F9FB), Color(0xFFE9EBEF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 18.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 32),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.teal.shade700,
                      child: Icon(Icons.person, color: Colors.white, size: 28),
                    ),
                    SizedBox(width: 11),
                    Text(
                      "Hi Himu 👋",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.1,
                        color: Colors.teal.shade800,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14),
                Text(
                  "Elevate your self-care with HealthMate AI.",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey.shade800,
                  ),
                ),
                SizedBox(height: 28),
                // Bar chart container
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.96),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.tealAccent.withOpacity(0.12),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Your Skin Insights",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal.shade600,
                        ),
                      ),
                      SizedBox(height: 16),
                      SizedBox(
                        height: 140,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: 100,
                            barTouchData: BarTouchData(enabled: false),
                            titlesData: FlTitlesData(
                              leftTitles: AxisTitles(),
                              topTitles: AxisTitles(),
                              rightTitles: AxisTitles(),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) => Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text(
                                      labels[value.toInt()],
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade700,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            gridData: FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            barGroups: barData,
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(barData.length, (i) {
                          return Column(
                            children: [
                              Text(
                                '${barData[i].barRods[0].toY.toInt()}%',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: barData[i].barRods[0].color,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                labels[i],
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 25),
                HomeActionCard(
                  icon: Icons.camera_alt,
                  title: "Scan Face/Skin",
                  subtitle: "Scan and analyze your skin with AI.",
                  accentColor: Colors.teal,
                  onTap: () => Navigator.pushNamed(context, '/scan'),
                ),
                HomeActionCard(
                  icon: Icons.chat_bubble_outline,
                  title: "Chat with AI",
                  subtitle: "Get instant health guidance.",
                  accentColor: Colors.deepPurple,
                  onTap: () => Navigator.pushNamed(context, '/chat'),
                ),
                HomeActionCard(
                  icon: Icons.edit_note,
                  title: "Log Symptoms",
                  subtitle: "Track your health symptoms.",
                  accentColor: Colors.orange,
                  onTap: () {}, // Placeholder
                ),
                SizedBox(height: 20), // optional spacing at bottom
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomNavBar(selectedIndex: 0),
    );
  }
}

class HomeActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;

  HomeActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 10),
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.93),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.12),
              blurRadius: 34,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.17),
                shape: BoxShape.circle,
              ),
              padding: EdgeInsets.all(14),
              child: Icon(icon, color: accentColor, size: 28),
            ),
            SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      color: accentColor,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade800,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 18, color: accentColor),
          ],
        ),
      ),
    );
  }
}

class CustomNavBar extends StatelessWidget {
  final int selectedIndex;

  CustomNavBar({required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24, left: 20, right: 20),
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.tealAccent.withOpacity(0.12),
              blurRadius: 30,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _SexyNavItem(
              icon: Icons.home,
              selected: selectedIndex == 0,
              onTap: () => Navigator.pushReplacementNamed(context, '/home'),
            ),
            _SexyNavItem(
              icon: Icons.chat_bubble_outline,
              selected: selectedIndex == 1,
              onTap: () => Navigator.pushReplacementNamed(context, '/chat'),
            ),
            _SexyNavItem(
              icon: Icons.trending_up,
              selected: selectedIndex == 2,
              onTap: () => Navigator.pushReplacementNamed(context, '/trends'),
            ),
            _SexyNavItem(
              icon: Icons.person,
              selected: selectedIndex == 3,
              onTap: () => Navigator.pushReplacementNamed(context, '/profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SexyNavItem extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  _SexyNavItem({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color accent = Colors.teal.shade600;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        width: selected ? 52 : 44,
        height: selected ? 52 : 44,
        decoration: selected
            ? BoxDecoration(
                color: accent.withOpacity(0.18),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(0.13),
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
              )
            : null,
        child: Icon(
          icon,
          size: selected ? 28 : 25,
          color: selected ? accent : Colors.grey.shade500,
        ),
      ),
    );
  }
}
