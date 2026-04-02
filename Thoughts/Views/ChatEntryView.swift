//
//  ChatEntryView 2.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftData
import SwiftUI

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
						// TODO: Add a function to save as draft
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
			.onChange(of: manager.currentInputType) {
				if manager.currentInputType == .slider {
					Task { @MainActor in
						// TODO: Use the random delay from message (in ChatFlowManager)
						try? await Task.sleep(for: .milliseconds(1000))
						showSliderSheet = true
					}
				}
			}
			.sheet(isPresented: $showSliderSheet) {
				SliderSheet()
					.presentationDetents([.height(200)])
					.interactiveDismissDisabled()
			}
		}
	}

	@ViewBuilder
	private func InputBar() -> some View {
		Group {
			switch manager.currentInputType {
			case .text:
				HStack(spacing: 12) {
					TextField(
						manager.currentHelperText,
						text: $textInput,
						axis: .vertical
					)
					.padding(.horizontal, 20)
					.padding(.vertical, 10)
					.glassEffect(.clear, in: .rect)
					.background(.ultraThinMaterial)
					.clipShape(.rect(cornerRadius: 20, style: .circular))
					.lineLimit(1...4)
					.focused($isTextFieldFocused)
					.onSubmit { sendText() }

					Button {
						sendText()
					} label: {
						Image(systemName: "arrow.up.circle.fill")
							.font(.largeTitle)
							.foregroundStyle(
								textInput.trimmingCharacters(
									in: .whitespacesAndNewlines
								).isEmpty
									? Color(
										.tertiarySystemFill
									) : Theme.userBubbleBackground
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
					isTextFieldFocused = true
				}

			case .slider:
					VStack {
						EmptyView()
					}
					.padding(.bottom, 200)

			case .quickReply(let options):

				HStack(spacing: 12) {
					ForEach(options, id: \.self) { option in
						Button {
							manager.handleResponse(option)
						} label: {
							Text(option)
								.padding(.horizontal, 10)
								.padding(.vertical, 10)
						}
						.buttonStyle(.glassProminent)
						.tint(Theme.userBubbleBackground)
					}
				}
				.padding(.horizontal)

			case .finish:
				Button {
					manager.handleResponse("Continue")
					manager.save(context: modelContext)
					dismiss()
				} label: {
					Text("Continue")
						.padding(.horizontal, 10)
						.padding(.vertical, 10)
				}
				.buttonStyle(.glassProminent)
				.tint(Theme.userBubbleBackground)
				.padding()

			case .none:
				EmptyView()
			}

		}
		.animation(.spring(duration: 0.3), value: manager.currentInputType)
	}

	@ViewBuilder
	private func SliderSheet() -> some View {
		VStack(spacing: 16) {
			Text("Emotion Intensity")
				.font(.headline)

			HStack {
				Text("0")
					.font(.caption)
					.foregroundStyle(.secondary)
				Slider(value: $sliderValue, in: 0...10, step: 1)
					.tint(Theme.userBubbleBackground.gradient)
				Text("10")
					.font(.caption)
					.foregroundStyle(.secondary)
			}

			Text("Intensity: \(Int(sliderValue))")
				.font(.subheadline)
				.foregroundStyle(.secondary)

			Button("Confirm") {
				showSliderSheet = false
				manager.handleResponse("\(Int(sliderValue))")
			}
			.buttonStyle(.borderedProminent)
			.tint(Theme.userBubbleBackground.gradient)
		}
		.padding()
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

	@State private var textInput = ""
	@State private var sliderValue: Double = 5
	@FocusState private var isTextFieldFocused: Bool

	var body: some View {
		VStack {
			Spacer()
			Group {
				switch inputType {
				case .text:
					HStack(spacing: 12) {
						TextField(helperText, text: $textInput, axis: .vertical)
							.padding(.horizontal, 20)
							.padding(.vertical, 10)
							.background(.ultraThinMaterial)
							.clipShape(.rect(cornerRadius: 20, style: .circular))
							.lineLimit(1...4)
							.focused($isTextFieldFocused)

						Button {
						} label: {
							Image(systemName: "arrow.up.circle.fill")
								.font(.largeTitle)
								.foregroundStyle(Color(.tertiarySystemFill))
								.background(.ultraThinMaterial, in: .circle)
						}
						.disabled(true)
					}
					.padding()

				case .slider:
					VStack(spacing: 16) {
						Text("Emotion Intensity")
							.font(.headline)

						HStack {
							Text("0").font(.caption).foregroundStyle(.secondary)
							Slider(value: $sliderValue, in: 0...10, step: 1)
								.tint(Theme.userBubbleBackground.gradient)
							Text("10").font(.caption).foregroundStyle(.secondary)
						}

						Text("Intensity: \(Int(sliderValue))")
							.font(.subheadline)
							.foregroundStyle(.secondary)

						Button("Confirm") {}
							.buttonStyle(.borderedProminent)
							.tint(Theme.userBubbleBackground.gradient)
					}
					.padding()

				case .quickReply(let options):
					HStack(spacing: 12) {
						ForEach(options, id: \.self) { option in
							Button {
							} label: {
								Text(option)
									.padding(.horizontal, 10)
									.padding(.vertical, 10)
							}
							.buttonStyle(.glassProminent)
							.tint(Theme.userBubbleBackground)
						}
					}
					.padding(.horizontal)

				case .finish:
					Button {
					} label: {
						Text("Continue")
							.padding(.horizontal, 10)
							.padding(.vertical, 10)
					}
					.buttonStyle(.glassProminent)
					.tint(Theme.userBubbleBackground)
					.padding()

				case .none:
					Text("No input")
						.foregroundStyle(.secondary)
						.padding()
				}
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
	InputTypePreview(inputType: .quickReply(["Yes", "No"]), helperText: "")
}

#Preview("Input: Finish") {
	InputTypePreview(inputType: .finish, helperText: "")
}

#Preview("Input: None") {
	InputTypePreview(inputType: .none, helperText: "")
}
