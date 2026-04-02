//
//  ChatEntryView 2.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftData
import SwiftUI

let SHEET_HEIGHT: Set<PresentationDetent> = [.fraction(0.3)]

struct ChatEntryView: View {
	@Environment(\.modelContext) private var modelContext
	@Environment(\.dismiss) private var dismiss
	@State private var manager = ChatFlowManager()
	@State private var textInput = ""
	@State private var sliderValue: Double = 5
	@State private var showSliderSheet = false
	@State private var showCancelAlert = false
	@FocusState private var isTextFieldFocused: Bool

	var body: some View {
		NavigationStack {

			ScrollViewReader { proxy in
				ScrollView {
					LazyVStack(spacing: 12) {
						ForEach(manager.messages) { message in
							ChatBubbleView(message: message)
								.id(message.id)
								.transition(
									.move(edge: .bottom).combined(
										with: .opacity
									)
								)
						}

						if manager.isTyping {
							TypingIndicatorView()
								.id("typing")
								.transition(
									.move(edge: .bottom).combined(
										with: .opacity
									)
								)
						}
					}
					.padding()
				}
				.defaultScrollAnchor(.bottom)
				.animation(
					.spring(duration: 0.3),
					value: manager.messages.count
				)
				.animation(.spring(duration: 0.3), value: manager.isTyping)
				.onChange(of: manager.messages.count) {
					if let last = manager.messages.last {
						Task { @MainActor in
							try? await Task.sleep(for: .milliseconds(100))
							withAnimation {
								proxy.scrollTo(last.id, anchor: .bottom)
							}
						}
					}
				}
				.onChange(of: manager.isTyping) {
					if manager.isTyping {
						Task { @MainActor in
							try? await Task.sleep(for: .milliseconds(100))
							withAnimation {
								proxy.scrollTo("typing", anchor: .bottom)
							}
						}
					}
				}
				.safeAreaBar(edge: .bottom) {
					InputBar()
				}
			}

			.navigationTitle("New Entry")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .cancellationAction) {
					Button("Cancel", systemImage: "chevron.backward") {
						if manager.currentStep > 0 {
							showCancelAlert = true
						} else {
							dismiss()
						}
					}
					.confirmationDialog(
						"Discard Entry?",
						isPresented: $showCancelAlert
					) {
						Button("Discard", role: .destructive) {
							dismiss()
						}
						Button("Keep Writing", role: .close) {}
						// TODO: Add a function to save as draft (DEFERRED)
					} message: {
						Text(
							"You have an entry in progress. Are you sure you want to discard it?"
						)
					}
				}
			}
			.onAppear {
				manager.start()
			}
			.onChange(of: manager.isTyping) {
				if !manager.isTyping && manager.currentInputType == .slider {
					showSliderSheet = true
				}
			}
			.sheet(isPresented: $showSliderSheet) {
				SliderSheet()
			}
		}
	}

	@ViewBuilder
	func InputBar() -> some View {
		ChatEntryInputBar(
			inputType: manager.currentInputType,
			helperText: manager.currentHelperText,
			textInput: $textInput,
			isTextFieldFocused: $isTextFieldFocused,
			onSend: { _ in sendText() },
			onQuickReply: { manager.handleResponse($0) },
			onFinish: {
				manager.handleResponse("Continue")
				manager.save(context: modelContext)
				dismiss()
			}
		)
		.animation(
			.spring(duration: 0.5)
				.delay(Double(manager.lastTypingDelay) / 1000.0),
			value: manager.currentInputType
		)
	}

	@ViewBuilder
	func SliderSheet() -> some View {
		EmotionSlider(
			sliderValue: $sliderValue,
			showSliderSheet: $showSliderSheet,
			onConfirm: {
				manager.handleResponse(String(Int(sliderValue)))
			}
		)
		.presentationDetents(SHEET_HEIGHT)
		.interactiveDismissDisabled()
	}

	private func sendText() {
		let trimmed = textInput.trimmingCharacters(in: .whitespacesAndNewlines)
		guard !trimmed.isEmpty else { return }
		manager.handleResponse(trimmed)
		textInput = ""
	}
}

#Preview("Full Chat Flow") {
	ChatEntryView()
		.modelContainer(for: ThoughtRecord.self, inMemory: true)
}

// MARK: - Input Type Previews

private struct InputTypePreview: View {
	let inputType: InputType
	let helperText: String

	@State var showSheet: Bool = false
	@State private var textInput: String = ""
	@State private var emotionSliderValue: Double = 5
	@FocusState private var isFocused: Bool

	var body: some View {
		VStack {
			Spacer()
			ChatEntryInputBar(
				inputType: inputType,
				helperText: helperText,
				textInput: $textInput,
				isTextFieldFocused: $isFocused,
				onSend: { _ in },
				onQuickReply: { _ in },
				onFinish: {}
			)
			Spacer()
		}
		.sheet(isPresented: $showSheet) {
			EmotionSlider(
				sliderValue: $emotionSliderValue,
				showSliderSheet: $showSheet,
				onConfirm: {}
			)
			.presentationDetents(SHEET_HEIGHT)
			.interactiveDismissDisabled()
		}
		.onAppear {
			if inputType == .slider {
				showSheet = true
			}
		}
	}
}

#Preview("Input: Text") {
	InputTypePreview(inputType: .text, helperText: "Describe what happened...")
}

#Preview("Input: Slider") {
	InputTypePreview(inputType: .slider, helperText: "")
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
