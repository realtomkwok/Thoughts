//
//  InsightsView.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftUI
import SwiftData
import Charts

struct InsightsView: View {
	@Query(filter: #Predicate<ThoughtRecord> { $0.isComplete },
		   sort: \ThoughtRecord.createdAt)
	private var records: [ThoughtRecord]

	var body: some View {
		NavigationStack {
			Group {
				if records.count < 2 {
					ContentUnavailableView(
						"Not enough data",
						systemImage: "chart.bar",
						description: Text("Add at least 2 entries to see insights.")
					)
				} else {
					ScrollView {
						VStack(spacing: 24) {
							topTriggersChart
							emotionOverTimeChart
							thinkingTrapChart
						}
						.padding()
					}
				}
			}
			.navigationTitle("Insights")
		}
	}

	// MARK: - Top Triggers

	private var topTriggersChart: some View {
		VStack(alignment: .leading, spacing: 8) {
			Text("Top Triggers")
				.font(.headline)

			let triggers = TriggerAnalyser.topTriggers(from: records)

			if triggers.isEmpty {
				Text("No trigger words found.")
					.foregroundStyle(.secondary)
			} else {
				Chart(triggers) { item in
					BarMark(
						x: .value("Count", item.count),
						y: .value("Word", item.word)
					)
					.foregroundStyle(Theme.userBubbleBackground)
				}
				.frame(height: CGFloat(triggers.count * 40 + 20))
			}
		}
		.padding()
		.background(.regularMaterial)
		.clipShape(RoundedRectangle(cornerRadius: 12))
	}

	// MARK: - Emotion Over Time

	private var emotionOverTimeChart: some View {
		VStack(alignment: .leading, spacing: 8) {
			Text("Emotion Over Time")
				.font(.headline)

			let average = Double(records.reduce(0) { $0 + $1.emotionSliderValue }) / Double(records.count)

			Chart {
				ForEach(records) { record in
					LineMark(
						x: .value("Date", record.createdAt),
						y: .value("Intensity", record.emotionSliderValue)
					)
					.foregroundStyle(Theme.userBubbleBackground)

					PointMark(
						x: .value("Date", record.createdAt),
						y: .value("Intensity", record.emotionSliderValue)
					)
					.foregroundStyle(Theme.userBubbleBackground)
				}

				RuleMark(y: .value("Average", average))
					.foregroundStyle(.orange)
					.lineStyle(StrokeStyle(dash: [5, 5]))
					.annotation(position: .top, alignment: .trailing) {
						Text("Avg: \(String(format: "%.1f", average))")
							.font(.caption)
							.foregroundStyle(.orange)
					}
			}
			.chartYScale(domain: 0...10)
			.frame(height: 200)
		}
		.padding()
		.background(.regularMaterial)
		.clipShape(RoundedRectangle(cornerRadius: 12))
	}

	// MARK: - Thinking Trap Ratio

	private var thinkingTrapChart: some View {
		VStack(alignment: .leading, spacing: 8) {
			Text("Thinking Trap Ratio")
				.font(.headline)

			let trapCount = records.filter(\.isThinkingTrap).count
			let noTrapCount = records.count - trapCount

			Chart {
				SectorMark(angle: .value("Count", trapCount), innerRadius: .ratio(0.5))
					.foregroundStyle(.orange)
				SectorMark(angle: .value("Count", noTrapCount), innerRadius: .ratio(0.5))
					.foregroundStyle(Theme.userBubbleBackground)
			}
			.frame(height: 200)

			HStack(spacing: 16) {
				Label("Thinking trap (\(trapCount))", systemImage: "circle.fill")
					.foregroundStyle(.orange)
					.font(.caption)
				Label("No trap (\(noTrapCount))", systemImage: "circle.fill")
					.foregroundStyle(Theme.userBubbleBackground)
					.font(.caption)
			}
		}
		.padding()
		.background(.regularMaterial)
		.clipShape(RoundedRectangle(cornerRadius: 12))
	}
}

#Preview("Empty State") {
	InsightsView()
		.modelContainer(for: ThoughtRecord.self, inMemory: true)
}

#Preview("With Sample Data") {
	let container = try! ModelContainer(
		for: ThoughtRecord.self,
		configurations: ModelConfiguration(isStoredInMemoryOnly: true)
	)

	let sampleRecords: [ThoughtRecord] = [
		ThoughtRecord(
			createdAt: Calendar.current.date(byAdding: .day, value: -6, to: Date())!,
			situationTrigger: "Stressful work meeting with my manager about deadlines",
			automaticThoughts: "I'll never get this done on time",
			physicalSensations: "Tight chest, rapid heartbeat",
			behaviouralResponse: "Avoided eye contact, stayed quiet",
			isThinkingTrap: true,
			alternativeInterpretations: "I've met deadlines before under pressure",
			emotionIntensity: .high,
			emotionSliderValue: 8,
			isComplete: true
		),
		ThoughtRecord(
			createdAt: Calendar.current.date(byAdding: .day, value: -4, to: Date())!,
			situationTrigger: "Argument with friend about weekend plans",
			automaticThoughts: "They don't care about what I want",
			physicalSensations: "Tense shoulders, clenched jaw",
			behaviouralResponse: "Raised voice, then withdrew",
			isThinkingTrap: true,
			alternativeInterpretations: "They might have other commitments I don't know about",
			emotionIntensity: .medium,
			emotionSliderValue: 6,
			isComplete: true
		),
		ThoughtRecord(
			createdAt: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
			situationTrigger: "Morning commute was delayed by traffic",
			automaticThoughts: "This always happens to me",
			physicalSensations: "Slight headache",
			behaviouralResponse: "Listened to a podcast instead of stressing",
			isThinkingTrap: false,
			alternativeInterpretations: "Traffic is unpredictable, not personal",
			emotionIntensity: .low,
			emotionSliderValue: 3,
			isComplete: true
		),
		ThoughtRecord(
			createdAt: Calendar.current.date(byAdding: .day, value: -1, to: Date())!,
			situationTrigger: "Received critical feedback on work presentation from manager",
			automaticThoughts: "I'm not good enough for this job",
			physicalSensations: "Nausea, sweaty palms",
			behaviouralResponse: "Overworked to compensate",
			isThinkingTrap: true,
			alternativeInterpretations: "Feedback helps me grow; one presentation doesn't define my career",
			emotionIntensity: .extreme,
			emotionSliderValue: 9,
			isComplete: true
		),
	]

	for record in sampleRecords {
		container.mainContext.insert(record)
	}

	return InsightsView()
		.modelContainer(container)
}
