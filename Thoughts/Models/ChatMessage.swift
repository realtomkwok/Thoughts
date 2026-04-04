//
//  ChatMessage.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import Foundation
import SwiftUI

enum ChatRole: Equatable, Sendable {
	case app, user
}

enum InputType: Equatable {
	case text, slider, quickReply([QuickReply]), multiSelect([ReflectionQuestion]), complete, none
}

struct ChatMessage: Identifiable {
	let id = UUID()
	let role: ChatRole
	let content: String
	let timestamp = Date()
	let inputType: InputType
	let inputDelay: Int?
}

struct QuickReply: Equatable, Hashable {
	let text: String
	let colour: Color
}
