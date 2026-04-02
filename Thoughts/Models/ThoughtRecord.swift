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
	case low = 1
	case medium = 2
	case high = 3
	case extreme = 4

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
	var physicalSensations: String
	var behaviouralResponse: String
	var isThinkingTrap: Bool
	var alternativeInterpretations: String
	var emotionIntensity: EmotionIntensity
	var emotionSliderValue: Int
	var isComplete: Bool

	init(
		createdAt: Date = Date(),
		situationTrigger: String = "",
		automaticThoughts: String = "",
		physicalSensations: String = "",
		behaviouralResponse: String = "",
		isThinkingTrap: Bool = false,
		alternativeInterpretations: String = "",
		emotionIntensity: EmotionIntensity = .low,
		emotionSliderValue: Int = 0,
		isComplete: Bool = false
	) {
		self.createdAt = createdAt
		self.situationTrigger = situationTrigger
		self.automaticThoughts = automaticThoughts
		self.physicalSensations = physicalSensations
		self.behaviouralResponse = behaviouralResponse
		self.isThinkingTrap = isThinkingTrap
		self.alternativeInterpretations = alternativeInterpretations
		self.emotionIntensity = emotionIntensity
		self.emotionSliderValue = emotionSliderValue
		self.isComplete = isComplete
	}
}
