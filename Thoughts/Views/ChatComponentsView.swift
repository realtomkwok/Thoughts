//
//  ChatEntryView.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftUI
import SwiftData



// MARK: - Chat Bubble

struct ChatBubbleView: View {
	let message: ChatMessage

	var body: some View {
		HStack {
			if message.role == .user { Spacer(minLength: 60) }

			Text(message.content)
				.padding(12)
				.foregroundColor(message.role == .app ? .primary : .white)
				.background(
					message.role == .app ? Theme.appBubbleBackground : Theme.userBubbleBackground
				)
				.clipShape(RoundedRectangle(cornerRadius: 16))

			if message.role == .app { Spacer(minLength: 60) }
		}
	}
}

// MARK: - Typing Indicator

struct TypingIndicatorView: View {
	@State private var animating = false

	var body: some View {
		HStack {
			HStack(spacing: 4) {
				ForEach(0..<3, id: \.self) { index in
					Circle()
						.fill(Color.secondary)
						.frame(width: 8, height: 8)
						.offset(y: animating ? -2 : 2)
						// TODO: Add a tiny delay between each repeat; Also fix the issue that it doesn't animate when in use in the ChatEntryView
						.animation(
							.bouncy(duration: 0.8)
							.repeatForever(autoreverses: true)
							.delay(Double(index) * 0.15),
							value: animating
						)
				}
			}
			.padding(12)
			.background(Theme.appBubbleBackground)
			.clipShape(RoundedRectangle(cornerRadius: 16))

			Spacer()
		}
		.onAppear { animating = true }
	}
}

#Preview("App Bubble") {
	ChatBubbleView(
		message: ChatMessage(role: .app, content: "Hi there. What's on your mind?", inputType: .text, inputDelay: nil)
	)
	.padding()
}

#Preview("User Bubble") {
	ChatBubbleView(
		message: ChatMessage(role: .user, content: "I had a stressful meeting today.", inputType: .none, inputDelay: nil)
	)
	.padding()
}

#Preview("Long App Bubble") {
	ChatBubbleView(
		message: ChatMessage(
			role: .app,
			content: "Thanks for sharing that. It sounds like it was a really tough experience. Let's take a moment to explore what thoughts and feelings came up for you during that situation.",
			inputType: .text,
			inputDelay: nil
		)
	)
	.padding()
}

#Preview("Long User Bubble") {
	ChatBubbleView(
		message: ChatMessage(
			role: .user,
			content: "I felt like everyone was judging me when I stumbled over my words during the presentation. My mind went blank and I couldn't remember any of my key points. It was really embarrassing.",
			inputType: .none,
			inputDelay: nil
		)
	)
	.padding()
}

#Preview("Typing Indicator") {
	TypingIndicatorView()
		.padding()
}
