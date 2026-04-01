//
//  Item.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import Foundation
import SwiftData


enum EmotionIntensity: Int, Codable {
	case low = 1
	case medium = 2
	case high = 3
}

@Model
final class ThoughtRecord {
    var timestamp: Date

	// Entries
	var situationTrigger: String
	var automaticThoughts: String
	var physicalSensations: String
	var behaviouralResponse: String
	var isThinkingTrap: Bool
	var alternativeInterpretations: String
	var emotionIntensity: EmotionIntensity

	init(
		timestamp: Date,
		situationTrigger: String,
		automaticThoughts: String,
		physicalSensations: String,
		behaviouralResponse: String,
		isThinkingTrap: Bool,
		alternativeInterpretations: String,
		emotionIntensity: EmotionIntensity
	) {
        self.timestamp = timestamp
		self.situationTrigger = situationTrigger
		self.automaticThoughts = automaticThoughts
		self.physicalSensations = physicalSensations
		self.behaviouralResponse = behaviouralResponse
		self.isThinkingTrap = isThinkingTrap
		self.alternativeInterpretations = alternativeInterpretations
		self.emotionIntensity = emotionIntensity
    }
}
