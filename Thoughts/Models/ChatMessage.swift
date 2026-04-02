//
//  ChatMessage.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import Foundation

enum ChatRole {
	case app, user
}

enum InputType: Equatable {
	case text, slider, quickReply([String]), finish, none
}

struct ChatMessage: Identifiable {
	let id = UUID()
	let role: ChatRole
	let content: String
	let timestamp = Date()
	let inputType: InputType
	let inputDelay: Int?
}
