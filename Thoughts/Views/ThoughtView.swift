//
//  ThoughtView.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftUI

struct ThoughtView: View {
	let thought: ThoughtRecord

	var body: some View {
		List {
			Section("Situation") {
				Text(thought.situationTrigger)
			}

			Section("Automatic Thoughts") {
				Text(thought.automaticThoughts)
			}

			Section("Emotion Intensity") {
				Text("\(thought.emotionIntensity.label) (\(thought.emotionSliderValue)/10)")
			}

			Section("Physical Sensations") {
				Text(thought.physicalSensations)
			}

			Section("Behavioural Response") {
				Text(thought.behaviouralResponse)
			}

			Section("Thinking Trap") {
				Label(
					thought.isThinkingTrap ? "Yes" : "No",
					systemImage: thought.isThinkingTrap ? "exclamationmark.triangle.fill" : "checkmark.circle.fill"
				)
				.foregroundStyle(thought.isThinkingTrap ? .orange : .green)
			}

			Section("Alternative Interpretations") {
				Text(thought.alternativeInterpretations)
			}
		}
		.navigationTitle("Entry Details")
	}
}

#Preview("High Intensity, Thinking Trap") {
	let thought = ThoughtRecord(
		situationTrigger: "Test Situation",
		automaticThoughts: "Thought 1",
		physicalSensations: "Feeling",
		behaviouralResponse: "Behaviours",
		isThinkingTrap: true,
		alternativeInterpretations: "Automatic thoughts may not be true",
		emotionIntensity: .high,
		emotionSliderValue: 7
	)

	NavigationStack {
		ThoughtView(thought: thought)
	}
}

#Preview("Low Intensity, No Trap") {
	let thought = ThoughtRecord(
		situationTrigger: "Had a quiet morning at home",
		automaticThoughts: "Things are actually going okay today",
		physicalSensations: "Relaxed, no tension",
		behaviouralResponse: "Made a cup of tea and read a book",
		isThinkingTrap: false,
		alternativeInterpretations: "Not every day has to be productive to be good",
		emotionIntensity: .low,
		emotionSliderValue: 2
	)

	NavigationStack {
		ThoughtView(thought: thought)
	}
}

#Preview("Extreme Intensity") {
	let thought = ThoughtRecord(
		situationTrigger: "Received critical feedback from manager in front of the whole team during the quarterly review meeting",
		automaticThoughts: "I'm going to get fired. Everyone thinks I'm incompetent. I should never have taken this job. Nothing I do is ever good enough and it never will be.",
		physicalSensations: "Heart racing, sweating, tight chest, nausea, hands shaking uncontrollably, felt like I couldn't breathe",
		behaviouralResponse: "Left the meeting early, avoided colleagues for the rest of the day, stayed late to overwork on the project",
		isThinkingTrap: true,
		alternativeInterpretations: "Feedback is about one project, not my whole career. My manager may be trying to help me improve. Other colleagues have received similar feedback and it didn't affect their standing.",
		emotionIntensity: .extreme,
		emotionSliderValue: 10
	)

	NavigationStack {
		ThoughtView(thought: thought)
	}
}
