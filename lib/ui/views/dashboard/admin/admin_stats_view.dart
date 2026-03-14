import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';

class AdminStatsView extends StatelessWidget {
  const AdminStatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Vue d'ensemble", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            _buildStatsCards(),
            const SizedBox(height: 40),
            const Text("Répartition des corrections", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Container(
              height: 300,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: _buildChart(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('submissions').snapshots(),
      builder: (context, subSnap) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'student').snapshots(),
          builder: (context, userSnap) {
            final int totalSubmissions = subSnap.hasData ? subSnap.data!.docs.length : 0;
            final int totalStudents = userSnap.hasData ? userSnap.data!.docs.length : 0;
            
            int pending = 0;
            if (subSnap.hasData) {
              pending = subSnap.data!.docs.where((doc) => (doc.data() as Map)['status'] == 'En attente').length;
            }

            return Row(
              children: [
                Expanded(child: _StatCard(title: "Total Étudiants", value: "$totalStudents", icon: Icons.people, color: Colors.blue)),
                const SizedBox(width: 20),
                Expanded(child: _StatCard(title: "Dépôts Totaux", value: "$totalSubmissions", icon: Icons.folder, color: Colors.orange)),
                const SizedBox(width: 20),
                Expanded(child: _StatCard(title: "À Corriger", value: "$pending", icon: Icons.pending_actions, color: Colors.red)),
              ],
            );
          }
        );
      }
    );
  }

  Widget _buildChart() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('submissions').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        int corrected = 0;
        int pending = 0;
        for (var doc in snapshot.data!.docs) {
          final data = doc.data() as Map<String, dynamic>;
          if (data['status'] == 'Corrigé') corrected++;
          else pending++;
        }

        return BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: (corrected + pending).toDouble() + 5,
            barTouchData: BarTouchData(enabled: false),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    switch (value.toInt()) {
                      case 0: return const Text('En attente', style: TextStyle(fontWeight: FontWeight.bold));
                      case 1: return const Text('Corrigés', style: TextStyle(fontWeight: FontWeight.bold));
                      default: return const Text('');
                    }
                  },
                ),
              ),
              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            barGroups: [
              BarChartGroupData(
                x: 0,
                barRods: [BarChartRodData(toY: pending.toDouble(), color: Colors.redAccent, width: 40, borderRadius: BorderRadius.circular(8))],
              ),
              BarChartGroupData(
                x: 1,
                barRods: [BarChartRodData(toY: corrected.toDouble(), color: Colors.greenAccent, width: 40, borderRadius: BorderRadius.circular(8))],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
        ],
      ),
    );
  }
}