import 'package:flutter/material.dart';
import 'package:health_mate_ai/screens/analysis_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'home.dart';

class TrendsScreen extends StatefulWidget {
  @override
  _TrendsScreenState createState() => _TrendsScreenState();
}

class _TrendsScreenState extends State<TrendsScreen> {
  Box? skinAnalysisBox;

  @override
  void initState() {
    super.initState();
    Hive.openBox('skinAnalysis').then((box) {
      setState(() => skinAnalysisBox = box);
    });
  }

  double? _getLatestConfidence() {
    if (skinAnalysisBox == null || skinAnalysisBox!.isEmpty) return null;
    final last = skinAnalysisBox!.values.last;
    return (last['confidence'] as double) * 100;
  }

  String? _getLatestSkinType() {
    if (skinAnalysisBox == null || skinAnalysisBox!.isEmpty) return null;
    final last = skinAnalysisBox!.values.last;
    return last['skinType'];
  }

  @override
  Widget build(BuildContext context) {
    final latestConfidence = _getLatestConfidence();
    final skintype = _getLatestSkinType();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Your Progress',
          style: TextStyle(
            color: Colors.teal.shade800,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.teal.shade700),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8F9FB), Color(0xFFE9EBEF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card - Latest Analysis
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.teal.withOpacity(0.08),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.teal.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.analytics,
                            color: Colors.teal,
                            size: 24,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Latest Analysis',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal.shade800,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    if (latestConfidence != null && skintype != null) ...[
                      Text(
                        "Skin Type: $skintype",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            "Confidence: ",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          Text(
                            "${latestConfidence.toStringAsFixed(1)}%",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: latestConfidence / 100,
                        backgroundColor: Colors.teal.shade50,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
                      ),
                    ] else ...[
                      Text(
                        "No analysis data yet",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      Text(
                        "Take your first scan to see trends",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              SizedBox(height: 24),

              // Confidence Chart
              SizedBox(height: 20),

              // Hydration Level Chart
              _buildChartCard(
                title: 'Hydration Level',
                icon: Icons.water_drop,
                color: Colors.blue,
                child: _buildHydrationChart(),
                isComingSoon: true,
              ),

              SizedBox(height: 20),

              // Eye Fatigue Chart
              _buildChartCard(
                title: 'Eye Fatigue Analysis',
                icon: Icons.visibility,
                color: Colors.orange,
                child: _buildEyeFatigueChart(),
                isComingSoon: true,
              ),

              SizedBox(height: 30),

              // Timeline Button
              Container(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    showDragHandle: true,
                    isScrollControlled: true,
                    builder: (_) => AnalysisTimelineScreen(),
                  ),
                  icon: Icon(Icons.timeline, size: 20),
                  label: Text(
                    "View Analysis Timeline",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade600,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                ),
              ),

              SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomNavBar(selectedIndex: 2),
    );
  }

  Widget _buildChartCard({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
    bool isComingSoon = false,
  }) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
              if (isComingSoon)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "Coming Soon",
                    style: TextStyle(
                      fontSize: 12,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 48,
              color: Colors.grey.shade300,
            ),
            SizedBox(height: 12),
            Text(
              "No analysis yet",
              style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
            ),
            Text(
              "Take your first scan to see trends",
              style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfidenceChart(double confidence) {
    return Container(
      height: 200,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: 100,
          minY: 0,
          maxY: 100,
          lineBarsData: [
            LineChartBarData(
              spots: [FlSpot(0, 0), FlSpot(confidence, confidence)],
              isCurved: true,
              color: Colors.deepPurple,
              barWidth: 3,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) =>
                    FlDotCirclePainter(
                      radius: 6,
                      color: Colors.deepPurple,
                      strokeWidth: 2,
                      strokeColor: Colors.white,
                    ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.deepPurple.withOpacity(0.1),
              ),
            ),
          ],
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  Widget _buildHydrationChart() {
    return Container(
      height: 200,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: 10,
          minY: 0,
          maxY: 1000,
          lineBarsData: [
            LineChartBarData(
              spots: [
                FlSpot(0, 200),
                FlSpot(1, 260),
                FlSpot(2, 270),
                FlSpot(3, 460),
                FlSpot(4, 430),
                FlSpot(5, 620),
                FlSpot(6, 740),
                FlSpot(7, 900),
                FlSpot(8, 650),
                FlSpot(9, 720),
                FlSpot(10, 400),
              ],
              isCurved: true,
              color: Colors.blue,
              barWidth: 3,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.blue.withOpacity(0.1),
              ),
            ),
          ],
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  Widget _buildEyeFatigueChart() {
    return Container(
      height: 200,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: 10,
          minY: 0,
          maxY: 1000,
          lineBarsData: [
            LineChartBarData(
              spots: [
                FlSpot(0, 200),
                FlSpot(1, 220),
                FlSpot(2, 260),
                FlSpot(3, 430),
                FlSpot(4, 520),
                FlSpot(5, 300),
                FlSpot(6, 600),
                FlSpot(7, 900),
                FlSpot(8, 650),
                FlSpot(9, 700),
                FlSpot(10, 500),
              ],
              isCurved: true,
              color: Colors.orange,
              barWidth: 3,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.orange.withOpacity(0.1),
              ),
            ),
          ],
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
}

class TimelineEntry extends StatelessWidget {
  final String date;
  final String skinType;
  final String minimalRecommendation;

  TimelineEntry({
    required this.date,
    required this.skinType,
    required this.minimalRecommendation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            date,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.teal.shade700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            "Skin Type: $skinType",
            style: TextStyle(color: Colors.grey.shade700),
          ),
          SizedBox(height: 4),
          Text(
            minimalRecommendation,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
