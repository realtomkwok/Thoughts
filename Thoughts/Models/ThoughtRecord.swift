//
//  ThoughtRecord.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import Foundation
import SwiftData

enum EmotionIntensity: Int, Codable {
	// TODO: See if we can integrate it with State Of Mind API https://developer.apple.com/documentation/healthkit/hkstateofmind

	case low
	case medium
	case high
	case extreme 

	init(fromSliderValue value: Int) {
		switch value {
		case 0...3: self = .low
		case 4...6: self = .medium
		case 7...8: self = .high
		default: self = .extreme
		}
	}

	var label: String {
		switch self {
		case .low: "Low"
		case .medium: "Medium"
		case .high: "High"
		case .extreme: "Extreme"
		}
	}	
}

@Model
final class ThoughtRecord {
	var createdAt: Date
	var situationTrigger: String
	var automaticThoughts: String
	var isThinkingTrap: Bool
	var alternativeInterpretations: String
	var isComplete: Bool
	var reflectionResponses: [String: String]

	// Kept for future State of Mind API integration — not used in current flow
	var physicalSensations: String?
	var behaviouralResponse: String?
	var emotionIntensity: EmotionIntensity?
	var emotionSliderValue: Int?

	init(
		createdAt: Date = Date(),
		situationTrigger: String = "",
		automaticThoughts: String = "",
		isThinkingTrap: Bool = false,
		alternativeInterpretations: String = "",
		isComplete: Bool = false,
		reflectionResponses: [String: String] = [:],
		physicalSensations: String? = nil,
		behaviouralResponse: String? = nil,
		emotionIntensity: EmotionIntensity? = nil,
		emotionSliderValue: Int? = nil
	) {
		self.createdAt = createdAt
		self.situationTrigger = situationTrigger
		self.automaticThoughts = automaticThoughts
		self.isThinkingTrap = isThinkingTrap
		self.alternativeInterpretations = alternativeInterpretations
		self.isComplete = isComplete
		self.reflectionResponses = reflectionResponses
		self.physicalSensations = physicalSensations
		self.behaviouralResponse = behaviouralResponse
		self.emotionIntensity = emotionIntensity
		self.emotionSliderValue = emotionSliderValue
	}
}
