import 'package:akia/enums/enums.dart';
import 'package:akia/provider/task_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>().tasks;

    final total = tasks.length;
    final completed = tasks
        .where((t) => t.status == Status.completed)
        .toList()
        .length;
    final pending = tasks
        .where((t) => t.status == Status.pending)
        .toList()
        .length;

    final completedPct = total == 0 ? 0.0 : (completed / total) * 100;
    final pendingPct = total == 0 ? 0.0 : (pending / total) * 100;

    return Scaffold(
      backgroundColor: const Color(0xFFB59996),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        title: const Text(
          "Stats Analysis",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.1,
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            top: -100,
            left: 0,
            right: 0,
            child: Container(
              height: 350,
              decoration: const BoxDecoration(
                color: Color(0xFFA37772),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 50),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback:
                              (FlTouchEvent event, pieTouchResponse) {
                                setState(() {
                                  if (!event.isInterestedForInteractions ||
                                      pieTouchResponse == null ||
                                      pieTouchResponse.touchedSection == null) {
                                    touchedIndex = -1;
                                    return;
                                  }
                                  touchedIndex = pieTouchResponse
                                      .touchedSection!
                                      .touchedSectionIndex;
                                });
                              },
                        ),
                        startDegreeOffset: 270,
                        borderData: FlBorderData(show: false),
                        sectionsSpace: 8,
                        centerSpaceRadius: 0,
                        sections: _buildRealSections(completedPct, pendingPct),
                      ),
                    ),
                  ),
                ),

                _buildStatsCard(total, completed, pending),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildRealSections(
    double completedPct,
    double pendingPct,
  ) {
    return [
      PieChartSectionData(
        color: const Color(0xFF4AC4FF),
        value: completedPct == 0 && pendingPct == 0 ? 50 : completedPct,
        title: '${completedPct.toStringAsFixed(0)}%',
        radius: touchedIndex == 0 ? 120 : 110,
        titleStyle: _titleStyle(touchedIndex == 0),
      ),
      PieChartSectionData(
        color: const Color(0xFF70FF70),
        value: pendingPct == 0 && completedPct == 0 ? 50 : pendingPct,
        title: '${pendingPct.toStringAsFixed(0)}%',
        radius: touchedIndex == 1 ? 140 : 130,
        titleStyle: _titleStyle(touchedIndex == 1),
      ),

      PieChartSectionData(
        color: const Color(0xFFFF4B6E),
        value: 15,
        title: '15%',
        radius: touchedIndex == 2 ? 110 : 100,
        titleStyle: _titleStyle(touchedIndex == 2),
      ),
      PieChartSectionData(
        color: const Color(0xFFFFCE56),
        value: 10,
        title: '10%',
        radius: touchedIndex == 3 ? 110 : 100,
        titleStyle: _titleStyle(touchedIndex == 3),
      ),
    ];
  }

  TextStyle _titleStyle(bool isTouched) => TextStyle(
    fontSize: isTouched ? 22 : 16,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    shadows: const [Shadow(color: Colors.black45, blurRadius: 4)],
  );

  Widget _buildStatsCard(int total, int completed, int pending) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: const Color(0xFF5346FF),
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Completed Rate",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statItem("Total Tasks", total.toString()),
              _statItem("Pending", pending.toString()),
            ],
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statItem("Completed", completed.toString()),
              _statItem("Cancelled", "0"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
