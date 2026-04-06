//
//  ThoughtView.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftData
import SwiftUI

struct ThoughtView: View {
	@Environment(\.modelContext) private var modelContext
	@Environment(\.dismiss) private var dismiss
	@State private var showDeleteConfirmation = false

	let thought: ThoughtRecord

	var body: some View {
		List {
			Section("Situation") {
				Text(thought.situationTrigger)
			}

			Section("Automatic Thoughts") {
				Text(thought.automaticThoughts)
			}

			if !thought.reflectionResponses.isEmpty {
				Section("Reflections") {
					ForEach(
						ReflectionQuestion.all.filter {
							thought.reflectionResponses[$0.id] != nil
						}
					) { question in
						VStack(alignment: .leading, spacing: 8) {
							Text(question.shortLabel)
								.font(.caption)
								.foregroundStyle(.secondary)
							Text(thought.reflectionResponses[question.id] ?? "")
						}
					}
				}
			}

			Section("Thinking Trap") {
				Label(
					thought.isThinkingTrap ? "Yes" : "No",
					systemImage: thought.isThinkingTrap
						? "exclamationmark.triangle.fill"
						: "checkmark.circle.fill"
				)
				.foregroundStyle(thought.isThinkingTrap ? .orange : .green)
			}

			Section("Alternative Interpretations") {
				Text(thought.alternativeInterpretations)
			}

			if let intensity = thought.emotionIntensity,
				let slider = thought.emotionSliderValue
			{
				Section("Emotion Intensity") {
					Text("\(intensity.label) (\(slider)/10)")
				}
			}

			if let sensations = thought.physicalSensations, !sensations.isEmpty
			{
				Section("Physical Sensations") {
					Text(sensations)
				}
			}

			if let behaviour = thought.behaviouralResponse, !behaviour.isEmpty {
				Section("Behavioural Response") {
					Text(behaviour)
				}
			}
		}
		.navigationTitle(thought.createdAt.formatted(date: .abbreviated, time: .shortened))
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			ToolbarItem(placement: .destructiveAction) {
				Button("Delete", systemImage: "trash", role: .destructive) {
					showDeleteConfirmation = true
				}
				.confirmationDialog(
					"Delete Entry?",
					isPresented: $showDeleteConfirmation
				) {
					Button("Delete", role: .destructive) {
						modelContext.delete(thought)
						dismiss()
					}
				} message: {
					Text("This entry will be permanently deleted.")
				}
			}
		}

	}
}

#Preview("With Reflections") {
	let thought = ThoughtRecord(
		situationTrigger: "Test Situation",
		automaticThoughts: "I'll never be good enough",
		isThinkingTrap: true,
		alternativeInterpretations:
			"This automatic thought may not be true — one setback doesn't define my abilities.",
		reflectionResponses: [
			"certainty":
				"No, I can't know this for certain. There are times I've done well.",
			"evidence":
				"The only evidence is this one meeting. I've had good reviews before.",
			"emotionDriven":
				"Yes, I think the embarrassment is making everything feel worse than it is.",
		]
	)

	NavigationStack {
		ThoughtView(thought: thought)
	}
}

#Preview("No Trap, No Reflections") {
	let thought = ThoughtRecord(
		situationTrigger: "Had a quiet morning at home",
		automaticThoughts: "Things are actually going okay today",
		isThinkingTrap: false,
		alternativeInterpretations:
			"Not every day has to be productive to be good"
	)

	NavigationStack {
		ThoughtView(thought: thought)
	}
}

#Preview("With Legacy Fields") {
	let thought = ThoughtRecord(
		situationTrigger: "Received critical feedback from manager",
		automaticThoughts: "I'm going to get fired.",
		isThinkingTrap: true,
		alternativeInterpretations:
			"Feedback is about one project, not my whole career.",
		reflectionResponses: [
			"copeAbility":
				"I could update my CV and start networking. I have savings for a few months."
		],
		physicalSensations: "Heart racing, tight chest",
		behaviouralResponse: "Left the meeting early",
		emotionIntensity: .extreme,
		emotionSliderValue: 10
	)

	NavigationStack {
		ThoughtView(thought: thought)
	}
}
