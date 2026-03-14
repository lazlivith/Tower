import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class StudentStatsView extends StatelessWidget {
	final int lessonsCompleted;
	final int totalLessons;

	const StudentStatsView({
		super.key,
		required this.lessonsCompleted,
		required this.totalLessons,
	});

	@override
	Widget build(BuildContext context) {
		final double progression = totalLessons == 0 ? 0 : (lessonsCompleted / totalLessons) * 100;
		return Padding(
			padding: const EdgeInsets.all(32.0),
			child: Column(
				mainAxisAlignment: MainAxisAlignment.center,
				children: [
					const Text(
						'Votre progression',
						style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
					),
					const SizedBox(height: 32),
					SizedBox(
						height: 200,
						width: 200,
						child: Stack(
							alignment: Alignment.center,
							children: [
								PieChart(
									PieChartData(
										sections: [
											PieChartSectionData(
												value: progression,
												color: const Color(0xFFFFC107),
												radius: 60,
												title: '',
											),
											PieChartSectionData(
												value: 100 - progression,
												color: Colors.grey[300],
												radius: 60,
												title: '',
											),
										],
										sectionsSpace: 0,
										centerSpaceRadius: 50,
									),
								),
								Column(
									mainAxisAlignment: MainAxisAlignment.center,
									children: [
										Text(
											'${progression.toStringAsFixed(1)}%',
											style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black),
										),
										const Text('complété', style: TextStyle(fontSize: 16)),
									],
								),
							],
						),
					),
					const SizedBox(height: 32),
					LinearProgressIndicator(
						value: progression / 100,
						minHeight: 16,
						backgroundColor: Colors.grey[300],
						color: const Color(0xFFFFC107),
					),
					const SizedBox(height: 8),
					Text('Leçons complétées : $lessonsCompleted / $totalLessons'),
				],
			),
		);
	}
}
