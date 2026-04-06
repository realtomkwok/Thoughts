//
//  TriggerAnalyser.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import Foundation

struct TriggerCount: Identifiable {
	let id = UUID()
	let word: String
	let count: Int
}

enum TriggerAnalyser {
	private static let stopWords: Set<String> = [
		"a", "an", "the", "and", "or", "but", "in", "on", "at", "to", "for",
		"of", "with", "by", "is", "was", "are", "were", "be", "been", "being",
		"have", "has", "had", "do", "does", "did", "will", "would", "could",
		"should", "may", "might", "shall", "can", "i", "me", "my", "we", "you",
		"he", "she", "it", "they", "them", "this", "that", "what", "which",
		"who", "when", "where", "how", "not", "no", "so", "if", "then",
		"than", "too", "very", "just", "about", "up", "out", "into", "from",
		"as", "all", "some", "any", "each", "every", "am", "its", "our",
		"their", "your", "his", "her"
	]

	static func topTriggers(from records: [ThoughtRecord], limit: Int = 5) -> [TriggerCount] {
		var frequency: [String: Int] = [:]

		for record in records {
			let words = record.situationTrigger
				.lowercased()
				.components(separatedBy: CharacterSet.alphanumerics.inverted)
				.filter { $0.count > 2 && !stopWords.contains($0) }

			for word in Set(words) {
				frequency[word, default: 0] += 1
			}
		}

		return frequency
			.sorted { $0.value > $1.value }
			.prefix(limit)
			.map { TriggerCount(word: $0.key, count: $0.value) }
	}
}
