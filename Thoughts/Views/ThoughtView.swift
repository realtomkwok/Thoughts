//
//  ThoughtView.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftUI
import SwiftData

struct ThoughtView: View {
	let thought: ThoughtRecord

	var body: some View {
		List {
			Section {
				Text(thought.situationTrigger)
			}
		}
	}
}

#Preview {
	let thought = ThoughtRecord(
		timestamp: Date(),
		situationTrigger: "Test Situation",
		automaticThoughts: "Thought 1",
		physicalSensations: "Feeling",
		behaviouralResponse: "Behaviours",
		isThinkingTrap: true,
		alternativeInterpretations: "automatic thoughts may not be true",
		emotionIntensity: .high
	)

	ThoughtView(thought: thought)
}
