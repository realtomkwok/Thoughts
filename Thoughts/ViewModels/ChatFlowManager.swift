//
//  ChatFlowManager.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import Foundation
import SwiftData
import SwiftUI

enum FlowPhase: Equatable {
	case capture(step: Int)      // 0 = situation, 1 = automatic thoughts
	case selectQuestions          // multi-select screen
	case reflect(index: Int)     // walking through selected questions one by one
	case evaluate                // thinking trap yes/no
	case reframe                 // alternative interpretations
	case closing                 // "well done" message
	case complete                // "saved" message + trigger save
}

@Observable
@MainActor
final class ChatFlowManager {
	var messages: [ChatMessage] = []
	var currentPhase: FlowPhase = .capture(step: 0)
	var isTyping = false
	var isComplete = false
	var lastTypingDelay: Int = 0

	private var draft = ThoughtRecord()
	private var selectedQuestions: [ReflectionQuestion] = []

	// TODO: Prompts can be generated from Foundation Model LLM based on the question type and answer (LOW-PRIORITY)

	func start() {
		currentPhase = .capture(step: 0)
		messages = []
		isComplete = false
		draft = ThoughtRecord()
		selectedQuestions = []
		appendAppMessage(
			"Hi there. Let's walk through what's on your mind. What situation or event triggered these thoughts?",
			inputType: .text
		)
	}

	func handleResponse(_ response: String) {
		switch currentPhase {
		case .capture(step: 0):
			appendUserMessage(response)
			draft.situationTrigger = response
			currentPhase = .capture(step: 1)
			appendAppMessage(
				"Thanks for sharing that. What automatic thoughts came to mind in that moment?",
				inputType: .text
			)

		case .capture(step: 1):
			appendUserMessage(response)
			draft.automaticThoughts = response
			currentPhase = .selectQuestions
			appendAppMessage(
				"Let's take a closer look at that thought. Choose any of the questions below that feel relevant — you don't need to answer them all.",
				inputType: .multiSelect(ReflectionQuestion.all)
			)

		case .selectQuestions:
			let selectedIDs = Set(response.components(separatedBy: ","))
			selectedQuestions = ReflectionQuestion.all.filter { selectedIDs.contains($0.id) }
			let count = selectedQuestions.count
			if count > 0 {
				appendUserMessage(count == 1 ? "Selected 1 question" : "Selected \(count) questions")
			}
			if selectedQuestions.isEmpty {
				currentPhase = .evaluate
				appendEvaluatePrompt()
			} else {
				currentPhase = .reflect(index: 0)
				appendReflectionPrompt(at: 0)
			}

		case .reflect(let index):
			appendUserMessage(response)
			draft.reflectionResponses[selectedQuestions[index].id] = response
			let nextIndex = index + 1
			if nextIndex < selectedQuestions.count {
				currentPhase = .reflect(index: nextIndex)
				appendReflectionPrompt(at: nextIndex)
			} else {
				currentPhase = .evaluate
				appendEvaluatePrompt()
			}

		case .evaluate:
			appendUserMessage(response)
			draft.isThinkingTrap = (response.lowercased() == "yes")
			currentPhase = .reframe
			appendAppMessage(
				"What's an alternative way to interpret this situation? Try to include \"this automatic thought may not be true\" and \"even if it is, I could cope.\"",
				inputType: .text
			)

		case .reframe:
			appendUserMessage(response)
			draft.alternativeInterpretations = response
			currentPhase = .closing
			appendAppMessage(
				"Well done for working through this. Taking the time to reflect is a real strength. Remember — thoughts aren't facts, and you can always revisit this entry.",
				inputType: .complete
			)

		case .closing:
			currentPhase = .complete
			appendAppMessage(
				"Your thought record has been saved.",
				inputType: .none
			)

		case .complete:
			break

		default:
			break
		}
	}

	func save(context: ModelContext) {
		draft.isComplete = true
		draft.createdAt = Date()
		context.insert(draft)
		isComplete = true
	}

	var currentInputType: InputType {
		if let last = messages.last(where: { $0.role == .app }) {
			return last.inputType
		}
		return .none
	}

	var currentHelperText: String {
		switch currentPhase {
		case .capture(step: 0): return "Describe what happened..."
		case .capture(step: 1): return "What went through your mind..."
		case .reflect: return "Take your time..."
		case .reframe: return "Try a different perspective..."
		default: return ""
		}
	}

	var currentStep: Int {
		switch currentPhase {
		case .capture(let step): return step
		case .selectQuestions: return 2
		case .reflect(let index): return 3 + index
		case .evaluate: return 3 + selectedQuestions.count
		case .reframe: return 4 + selectedQuestions.count
		case .closing: return 5 + selectedQuestions.count
		case .complete: return 6 + selectedQuestions.count
		}
	}

	// MARK: - Private

	private func appendUserMessage(_ content: String) {
		let message = ChatMessage(
			role: .user,
			content: content,
			inputType: .none,
			inputDelay: nil
		)
		messages.append(message)
	}

	private func appendReflectionPrompt(at index: Int) {
		let question = selectedQuestions[index]
		let prompt = question.prompt(with: draft.automaticThoughts)
		appendAppMessage(prompt, inputType: .text)
	}

	private func appendEvaluatePrompt() {
		appendAppMessage(
			"Having reflected on those questions — do you think this might be a thinking trap?",
			inputType: .quickReply([
				QuickReply(text: "Yes", colour: .teal),
				QuickReply(text: "No", colour: Color(.systemFill)),
			])
		)
	}

	private func appendAppMessage(_ content: String, inputType: InputType) {
		isTyping = true

		Task {
			let delay = Int.random(in: 400...1200)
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
