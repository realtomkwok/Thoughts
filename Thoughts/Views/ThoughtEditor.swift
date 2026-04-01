//
//  ThoughtEditor.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftUI

struct ThoughtEditor: View {
	@Environment(\.dismiss) private var dismiss

	let thought: ThoughtRecord?

	@State var situationTrigger = ""
	@State var automaticThoughts = ""
	@State var physicalSensations = ""
	@State var behaviouralResponse = ""
	@State var isThinkingTrap = false
	@State var alternativeInterpretations = ""
	@State var emotionIntensity: EmotionIntensity = .medium

	var body: some View {
		NavigationStack {
			Form {
				TextField("Situation/Trigger", text: $situationTrigger)
			}
			.toolbar {
				ToolbarItem(placement: .principal, content: {
					Text("New Thought")
				})
				ToolbarItem(placement: .cancellationAction, content: {
					Button {
						// Dismiss if there's no new entry
						dismiss()
						// OR pop up a confirmation window
					} label: {
						Label("Cancel", systemImage: "xmark")
					}
				})
			}
		}
	}
}

#Preview {
	ThoughtEditor(thought: nil)
}
