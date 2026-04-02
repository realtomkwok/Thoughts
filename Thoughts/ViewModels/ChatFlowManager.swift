//
//  ChatFlowManager.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import Foundation
import SwiftData
import SwiftUI

@Observable
@MainActor
final class ChatFlowManager {
	var messages: [ChatMessage] = []
	var currentStep = 0
	var isTyping = false
	var isComplete = false
	var lastTypingDelay: Int = 0

	private var draft = ThoughtRecord()

	// TODO: Prompts can be generated from Foundation Model LLM based on the question type and answer (LOW-PRIORITY)

	private struct Step {
		let prompt: String
		let inputType: InputType
		let helperText: String
	}

	private let steps: [Step] = [
		Step(
			prompt:
				"Hi there. Let's walk through what's on your mind. What situation or event triggered these thoughts?",
			inputType: .text,
			helperText: "Describe what happened..."
		),
		Step(
			prompt:
				"Thanks for sharing that. What automatic thoughts came to mind in that moment?",
			inputType: .text,
			helperText: "What went through your mind..."
		),
		Step(
			prompt:
				"On a scale of 0 to 10, how intense were the emotions you felt?",
			inputType: .slider,
			helperText: ""
		),
		Step(
			prompt:
				"Did you notice any physical sensations? Things like tension, rapid heartbeat, or a knot in your stomach?",
			inputType: .text,
			helperText: "e.g. tension, rapid heartbeat..."
		),
		Step(
			prompt:
				"How did you respond behaviourally? What did you do or feel like doing?",
			inputType: .text,
			helperText: "What did you do or feel like doing..."
		),
		Step(
			prompt:
				"Do you think this might be a thinking trap — a pattern where your mind jumps to conclusions that aren't fully supported by evidence?",
			inputType:
					.quickReply(
						[
							QuickReply(text: "Yes", colour: .teal),
							QuickReply(text: "No", colour: .gray)
						]
					),
			helperText: ""
		),
		Step(
			prompt:
				"Now let's try to reframe. Can you think of any alternative interpretations of this situation?",
			inputType: .text,
			helperText: "Try a different perspective..."
		),
		Step(
			prompt:
				"Well done for working through this. Taking the time to reflect is a real strength. Remember — thoughts aren't facts, and you can always revisit this entry.",
			inputType: .complete,
			helperText: ""
		),
		Step(
			prompt: "Your thought record has been saved.",
			inputType: .none,
			helperText: ""
		),
	]

	func start() {
		currentStep = 0
		messages = []
		isComplete = false
		draft = ThoughtRecord()
		appendAppMessage(steps[0].prompt, inputType: steps[0].inputType)
	}

	func handleResponse(_ response: String) {
		let userMessage = ChatMessage(
			role: .user,
			content: response,
			inputType: .none,
			inputDelay: nil
		)
		messages.append(userMessage)

		switch currentStep {
		case 0:
			draft.situationTrigger = response
		case 1:
			draft.automaticThoughts = response
		case 2:
			let value = Int(response) ?? 5
			draft.emotionSliderValue = value
			draft.emotionIntensity = EmotionIntensity(fromSliderValue: value)
		case 3:
			draft.physicalSensations = response
		case 4:
			draft.behaviouralResponse = response
		case 5:
			draft.isThinkingTrap = (response.lowercased() == "yes")
		case 6:
			draft.alternativeInterpretations = response
		default:
			break
		}

		currentStep += 1

		if currentStep < steps.count {
			let step = steps[currentStep]
			appendAppMessage(step.prompt, inputType: step.inputType)
		}
	}

	func save(context: ModelContext) {
		draft.isComplete = true
		draft.createdAt = Date()
		context.insert(draft)
		isComplete = true
	}

	var currentInputType: InputType {
		guard currentStep < steps.count else { return .none }
		return steps[currentStep].inputType
	}

	var currentHelperText: String {
		guard currentStep < steps.count else { return "" }
		return steps[currentStep].helperText
	}

	private func appendAppMessage(_ content: String, inputType: InputType) {
		isTyping = true

		Task {
			let delay = Int.random(in: 400...900)
			lastTypingDelay = delay
			try? await Task.sleep(for: .milliseconds(delay))
			let message = ChatMessage(
				role: .app,
				content: content,
				inputType: inputType,
				inputDelay: delay
			)
			messages.append(message)
			isTyping = false
		}
	}
}
