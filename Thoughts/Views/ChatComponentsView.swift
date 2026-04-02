//
//  ChatEntryView.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftData
import SwiftUI

// MARK: - Chat Bubble

struct ChatBubbleView: View {
	let message: ChatMessage

	var body: some View {
		HStack {
			if message.role == .user { Spacer(minLength: 60) }

			Text(message.content)
				.padding(.horizontal, 16)
				.padding(.vertical, 12)
				.foregroundColor(message.role == .app ? .primary : .white)
				.glassEffect(
					.clear.tint(
						message.role == .app
							? Theme.appBubbleBackground
							: Theme.userBubbleBackground
					),
					in: .rect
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
						.animation(
							.bouncy(duration: 0.6, extraBounce: 0.2)
								.repeatForever(autoreverses: true)
								.delay(Double(index) * 0.2),
							value: animating
						)
				}
			}
			.padding(.horizontal, 16)
			.padding(.vertical, 12)
			.background(Theme.appBubbleBackground)
			.clipShape(.capsule)

			Spacer()
		}
		.onAppear { animating = true }
		.onDisappear { animating = false }
	}
}

// MARK: - Input Bar

struct ChatEntryInputBar: View {
	let inputType: InputType
	let helperText: String
	@Binding var textInput: String
	var isTextFieldFocused: FocusState<Bool>.Binding
	var onSend: ((String) -> Void)?
	var onQuickReply: ((String) -> Void)?
	var onFinish: (() -> Void)?

	var body: some View {
		Group {
			switch inputType {
			case .slider:
				VStack {
					EmptyView()
				}
				.padding(.bottom, 200)

			case .quickReply(let options):
				HStack(spacing: 12) {
					ForEach(options, id: \.hashValue) { option in
						Button {
							onQuickReply?(option.text)
						} label: {
							Text(option.text)
								.padding(.horizontal, 10)
								.padding(.vertical, 10)
						}
						.buttonStyle(.glassProminent)
						.tint(option.colour)
					}
				}
				.padding()

			case .complete:
				Button("Complete", systemImage: "checkmark") {
					onFinish?()
				}
				.font(.headline)
				.controlSize(.large)
				.buttonStyle(.glassProminent)
				.tint(Theme.userBubbleBackground)
				.padding()

			default:
				HStack(spacing: 12) {
					TextField(
						helperText,
						text: $textInput,
						axis: .vertical
					)
					.padding(.horizontal, 20)
					.padding(.vertical, 10)
					.glassEffect(.clear, in: .rect)
					.background(.ultraThinMaterial)
					.clipShape(.rect(cornerRadius: 20, style: .circular))
					.lineLimit(1...4)
					.focused(isTextFieldFocused)
					.onSubmit { onSend?(textInput) }

					Button {
						onSend?(textInput)
					} label: {
						Image(systemName: "arrow.up.circle.fill")
							.font(.largeTitle)
							.foregroundStyle(
								textInput.trimmingCharacters(
									in: .whitespacesAndNewlines
								).isEmpty
									? Color(.tertiarySystemFill)
									: Theme.userBubbleBackground
							)
							.background(.ultraThinMaterial, in: .circle)
					}
					.disabled(
						textInput.trimmingCharacters(
							in: .whitespacesAndNewlines
						).isEmpty
					)
				}
				.padding()
				.onAppear {
					isTextFieldFocused.wrappedValue = true
				}
			}
		}
	}
}

struct EmotionSlider: View {
	@Binding var sliderValue: Double
	@Binding var showSliderSheet: Bool
	var onConfirm: (() -> Void)

	private var intensityLvl: String {
		return EmotionIntensity(fromSliderValue: Int(sliderValue)).label
	}

	var body: some View {
		VStack(spacing: 16) {
			VStack(alignment: .center, spacing: 2) {
				Text("\(Int(sliderValue))")
					.font(.headline)
					.contentTransition(.numericText(value: sliderValue))

				Text(intensityLvl)
					.font(.largeTitle)
					.fontWeight(.medium)
					.tracking(-0.8)
					.contentTransition(.numericText(value: sliderValue))
			}

			.animation(.bouncy, value: sliderValue)

			Slider(value: $sliderValue, in: 1...10) {
				Text("Value")
			} currentValueLabel: {
				Text(String(sliderValue))
			} minimumValueLabel: {
				Text("🍃")
			} maximumValueLabel: {
				Text("🌪️")
			} ticks: {
				SliderTickContentForEach(
					stride(from: 0, through: 10, by: 1).map { $0 },
					id: \.self
				) { value in
					SliderTick(value)
				}
			}
			.tint(Theme.userBubbleBackground)

			Button("Confirm", systemImage: "arrow.up") {
				showSliderSheet = false
				onConfirm()
			}
			.padding()
			.font(.title)
			.fontWeight(.bold)
			.labelStyle(.iconOnly)
			.controlSize(.regular)
			.buttonStyle(.glassProminent)
			.buttonBorderShape(.circle)
			.tint(Theme.userBubbleBackground)
		}
		.padding()
	}
}

#Preview("Bubbles") {
	ScrollView(.vertical) {
		ChatBubbleView(
			message: ChatMessage(
				role: .app,
				content: "Hi there. What's on your mind?",
				inputType: .text,
				inputDelay: nil
			)
		)
		ChatBubbleView(
			message: ChatMessage(
				role: .user,
				content: "I had a stressful meeting today.",
				inputType: .none,
				inputDelay: nil
			)
		)
	}

	.padding()
}

#Preview("User Bubble") {
	ChatBubbleView(
		message: ChatMessage(
			role: .user,
			content: "I had a stressful meeting today.",
			inputType: .none,
			inputDelay: nil
		)
	)
	.padding()
}

#Preview("Long App Bubble") {
	ChatBubbleView(
		message: ChatMessage(
			role: .app,
			content:
				"Thanks for sharing that. It sounds like it was a really tough experience. Let's take a moment to explore what thoughts and feelings came up for you during that situation.",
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
			content:
				"I felt like everyone was judging me when I stumbled over my words during the presentation. My mind went blank and I couldn't remember any of my key points. It was really embarrassing.",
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
