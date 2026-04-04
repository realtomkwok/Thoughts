//
//  ReflectionQuestion.swift
//  Thoughts
//
//  Created by Tom Kwok on 3/4/2026.
//

import Foundation

struct ReflectionQuestion: Identifiable, Hashable {
	let id: String
	let shortLabel: String
	let fullPrompt: String

	func prompt(with thought: String) -> String {
		fullPrompt.replacingOccurrences(of: "{thought}", with: thought)
	}

	static let all: [ReflectionQuestion] = [
		ReflectionQuestion(
			id: "certainty",
			shortLabel: "Do I know for certain?",
			fullPrompt: "Do I know for certain that \"{thought}\" will happen or is true?"
		),
		ReflectionQuestion(
			id: "evidence",
			shortLabel: "What evidence do I have?",
			fullPrompt: "What evidence do I have for this thought — \"{thought}\"?"
		),
		ReflectionQuestion(
			id: "alternatives",
			shortLabel: "Could there be other explanations?",
			fullPrompt: "Could there be any other explanations for \"{thought}\"?"
		),
		ReflectionQuestion(
			id: "feelVsReal",
			shortLabel: "How much does it feel true?",
			fullPrompt: "How much does it *feel* like \"{thought}\" is true? What is a more *realistic* chance that it's true?"
		),
		ReflectionQuestion(
			id: "emotionDriven",
			shortLabel: "Is this driven by intense emotions?",
			fullPrompt: "Is this automatic thought — \"{thought}\" — driven by the intense emotions you're experiencing?"
		),
		ReflectionQuestion(
			id: "copeAbility",
			shortLabel: "Could I cope with it?",
			fullPrompt: "If \"{thought}\" was true, could you cope with it? How would you handle it?"
		),
		ReflectionQuestion(
			id: "liveWithIt",
			shortLabel: "Could I live with it?",
			fullPrompt: "Even if \"{thought}\" was true, could you live with it?"
		),
	]
}
