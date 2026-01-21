import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class MoodChart extends StatelessWidget {
  final List notes;

  MoodChart({required this.notes});

  @override
  Widget build(BuildContext context) {
    final moodData = _processMoodData();
    
    if (moodData.isEmpty) {
      return Container(
        height: 200,
        child: const Center(
          child: Text(
            "Belum ada data mood untuk ditampilkan",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      );
    }

    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Grafik Mood Harian",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 60,
                      getTitlesWidget: (value, meta) {
                        switch (value.toInt()) {
                          case 1:
                            return const Text('Kecewa', style: TextStyle(fontSize: 10));
                          case 2:
                            return const Text('Marah', style: TextStyle(fontSize: 10));
                          case 3:
                            return const Text('Sedih', style: TextStyle(fontSize: 10));
                          case 4:
                            return const Text('Senang', style: TextStyle(fontSize: 10));
                          default:
                            return const Text('');
                        }
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < moodData.length) {
                          final date = moodData[index].date;
                          return Text(
                            '${date.day}/${date.month}',
                            style: const TextStyle(fontSize: 10),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: true),
                minX: 0,
                maxX: (moodData.length - 1).toDouble(),
                minY: 0.5,
                maxY: 4.5,
                lineBarsData: [
                  LineChartBarData(
                    spots: moodData.asMap().entries.map((entry) {
                      return FlSpot(entry.key.toDouble(), entry.value.moodValue);
                    }).toList(),
                    isCurved: true,
                    color: Colors.blue,
                    barWidth: 3,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        Color dotColor;
                        switch (spot.y.toInt()) {
                          case 1:
                            dotColor = Colors.orange; // Kecewa
                            break;
                          case 2:
                            dotColor = Colors.red; // Marah
                            break;
                          case 3:
                            dotColor = Colors.blue; // Sedih
                            break;
                          case 4:
                            dotColor = Colors.green; // Senang
                            break;
                          default:
                            dotColor = Colors.grey;
                        }
                        return FlDotCirclePainter(
                          radius: 4,
                          color: dotColor,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _legendItem("😞", "Kecewa", Colors.orange),
        _legendItem("�", "Marah", Colors.red),
        _legendItem("�", "Sedih", Colors.blue),
        _legendItem("😊", "Senang", Colors.green),
      ],
    );
  }

  Widget _legendItem(String emoji, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(emoji, style: const TextStyle(fontSize: 12)),
        const SizedBox(width: 2),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }

  List<MoodDataPoint> _processMoodData() {
    Map<String, double> dailyMoods = {};
    
    // Group moods by date and calculate average if multiple entries per day
    for (var note in notes) {
      if (note["mood"] != null && note["date"] != null) {
        String dateKey = note["date"];
        double moodValue = _getMoodValue(note["mood"]);
        
        if (dailyMoods.containsKey(dateKey)) {
          // If multiple entries for same date, take average
          dailyMoods[dateKey] = (dailyMoods[dateKey]! + moodValue) / 2;
        } else {
          dailyMoods[dateKey] = moodValue;
        }
      }
    }
    
    // Convert to list and sort by date
    List<MoodDataPoint> moodData = [];
    dailyMoods.forEach((dateStr, moodValue) {
      try {
        List<String> dateParts = dateStr.split('/');
        if (dateParts.length == 3) {
          DateTime date = DateTime(
            int.parse(dateParts[2]), // year
            int.parse(dateParts[1]), // month
            int.parse(dateParts[0]), // day
          );
          moodData.add(MoodDataPoint(date: date, moodValue: moodValue));
        }
      } catch (e) {
        // Skip invalid dates
      }
    });
    
    // Sort by date
    moodData.sort((a, b) => a.date.compareTo(b.date));
    
    // Return last 7 days for better visualization
    if (moodData.length > 7) {
      return moodData.sublist(moodData.length - 7);
    }
    
    return moodData;
  }

  double _getMoodValue(String mood) {
    switch (mood) {
      case "Kecewa":
        return 1.0;
      case "Marah":
        return 2.0;
      case "Sedih":
        return 3.0;
      case "Senang":
        return 4.0;
      default:
        return 2.5; // Default fallback
    }
  }
}

class MoodDataPoint {
  final DateTime date;
  final double moodValue;

  MoodDataPoint({required this.date, required this.moodValue});
}