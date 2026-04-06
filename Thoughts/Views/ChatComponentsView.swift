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
				.clipShape(MessageTail(userMsg: message.role == .user))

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
			.glassEffect(.clear.tint(Theme.appBubbleBackground))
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
	@Binding var selectedQuestionIDs: Set<String>
	var isTextFieldFocused: FocusState<Bool>.Binding
	var onSend: ((String) -> Void)?
	var onQuickReply: ((String) -> Void)?
	var onMultiSelectConfirm: (() -> Void)?
	var onFinish: (() -> Void)?

	private var inputIsEmpty: Bool {
		textInput.trimmingCharacters(
			in: .whitespacesAndNewlines
		).isEmpty
	}

	var body: some View {
		Group {
			switch inputType {
			case .slider:
				EmptyView()

			case .multiSelect(let questions):
				VStack(spacing: 12) {
					ForEach(questions) { question in
						Button {
							withAnimation(.spring(duration: 0.25)) {
								if selectedQuestionIDs.contains(question.id) {
									selectedQuestionIDs.remove(question.id)
								} else {
									selectedQuestionIDs.insert(question.id)
								}
							}
						} label: {
							HStack {
								Text(question.shortLabel)
									.font(.headline)
									.foregroundStyle(
										selectedQuestionIDs
											.contains(question.id)
											? Color(.label)
											: Color(
												.secondaryLabel
											)
									)
									.multilineTextAlignment(.leading)
								Spacer()
								Image(
									systemName: selectedQuestionIDs.contains(
										question.id
									) ? "checkmark.circle.fill" : "circle"
								)
								.foregroundStyle(
									selectedQuestionIDs
										.contains(question.id)
										? Theme.userBubbleBackground
										: Color(
											.tertiaryLabel
										)
								)
							}
							.padding(.horizontal, 8)
							.padding(.vertical, 10)
						}
						.buttonStyle(.glass)
						.tint(
							selectedQuestionIDs.contains(question.id)
								? Theme.userBubbleBackground : .clear
						)
						.sensoryFeedback(
							.selection,
							trigger: selectedQuestionIDs.contains(question.id)
						)
					}

					Button("Continue") {
						onMultiSelectConfirm?()
					}
					.font(.headline)
					.controlSize(.large)
					.buttonStyle(.glassProminent)
					.tint(Theme.userBubbleBackground)
					.disabled(selectedQuestionIDs.isEmpty)
				}
				.padding()

			case .quickReply(let options):
				HStack(spacing: 12) {
					ForEach(options, id: \.hashValue) { option in
						Button {
							onQuickReply?(option.text)
						} label: {
							Text(option.text)
								.padding(.horizontal, 10)
								.padding(.vertical, 10)
								.font(.headline)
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
				HStack(alignment: .bottom, spacing: 12) {
					TextField(
						helperText,
						text: $textInput,
						axis: .vertical
					)
					.font(.body)
					.fontWeight(inputIsEmpty ? .regular : .medium)
					.padding(.horizontal, 20)
					.padding(.vertical, 13)
					.glassEffect(
						.regular,
						in: .rect(cornerRadius: 24, style: .circular)
					)
					.clipShape(.rect(cornerRadius: 24, style: .circular))
					.lineLimit(1...4)
					.focused(isTextFieldFocused)
					.onSubmit { onSend?(textInput) }
					.frame(minHeight: 44)

					Button {
						onSend?(textInput)
					} label: {
						Image(systemName: "arrow.up")
							.fontWeight(.bold)
							.foregroundStyle(
								inputIsEmpty
									? Color(.quaternaryLabel)
									: Color(.white)
							)
					}
					.buttonStyle(.glassProminent)
					.tint(Theme.userBubbleBackground)
					.controlSize(.large)
					.disabled(inputIsEmpty)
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

struct MessageTail: Shape {
	var userMsg: Bool

	func path(in rect: CGRect) -> Path {
		let path = UIBezierPath(
			roundedRect: rect,
			byRoundingCorners: [
				.topLeft,
				.topRight,
				userMsg ? .bottomLeft : .bottomRight,
			],
			cornerRadii: CGSize(width: 24, height: 24)
		)

		return Path(path.cgPath)
	}
}

// MARK: - Previews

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

// MARK: - Input Type Previews

private struct InputTypePreview: View {
	let inputType: InputType
	let helperText: String

	@State private var textInput: String = ""
	@State private var selectedQuestionIDs: Set<String> = []
	@FocusState private var isFocused: Bool

	var body: some View {
		VStack {
			Spacer()
			ChatEntryInputBar(
				inputType: inputType,
				helperText: helperText,
				textInput: $textInput,
				selectedQuestionIDs: $selectedQuestionIDs,
				isTextFieldFocused: $isFocused,
				onSend: { _ in },
				onQuickReply: { _ in },
				onMultiSelectConfirm: {},
				onFinish: {}
			)
			Spacer()
		}
	}
}

#Preview("Input: Text") {
	InputTypePreview(inputType: .text, helperText: "Describe what happened...")
}

#Preview("Input: Multi-Select") {
	InputTypePreview(
		inputType: .multiSelect(ReflectionQuestion.all),
		helperText: ""
	)
}

#Preview("Input: Quick Reply") {
	InputTypePreview(
		inputType: .quickReply([
			QuickReply(text: "Yes", colour: .teal),
			QuickReply(text: "No", colour: .gray),
		]),
		helperText: ""
	)
}

#Preview("Input: Finish") {
	InputTypePreview(inputType: .complete, helperText: "")
}

#Preview("Input: None") {
	InputTypePreview(inputType: .none, helperText: "")
}
