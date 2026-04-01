import SwiftUI
import SwiftData

struct ChatEntryView: View {
	@Environment(\.modelContext) private var modelContext
	@Environment(\.dismiss) private var dismiss
	@State private var manager = ChatFlowManager()
	@State private var textInput = ""
	@State private var sliderValue: Double = 5
	@FocusState private var isTextFieldFocused: Bool

	var body: some View {
		NavigationStack {
			VStack(spacing: 0) {
				ScrollViewReader { proxy in
					ScrollView {
						LazyVStack(spacing: 12) {
							ForEach(manager.messages) { message in
								ChatBubbleView(message: message)
									.id(message.id)
									.transition(.move(edge: .bottom).combined(with: .opacity))
							}

							if manager.isTyping {
								TypingIndicatorView()
									.id("typing")
									.transition(.move(edge: .bottom).combined(with: .opacity))
							}
						}
						.padding()
					}
					.animation(.spring(duration: 0.3), value: manager.messages.count)
					.animation(.spring(duration: 0.3), value: manager.isTyping)
					.onChange(of: manager.messages.count) {
						if let last = manager.messages.last {
							withAnimation {
								proxy.scrollTo(last.id, anchor: .bottom)
							}
						}
					}
					.onChange(of: manager.isTyping) {
						if manager.isTyping {
							withAnimation {
								proxy.scrollTo("typing", anchor: .bottom)
							}
						}
					}
					.safeAreaInset(edge: .bottom, spacing: 10) {
						InputBar()
					}
				}

				Divider()

				inputBar
			}
			.navigationTitle("New Entry")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .cancellationAction) {
					Button("Cancel", systemImage: "chevron.backward") { dismiss() }
				}
//				if manager.currentInputType == .none && !manager.isTyping {
//					ToolbarItem(placement: .confirmationAction) {
//						Button("Done") {
//							manager.save(context: modelContext)
//							dismiss()
//						}
//					}
//				}
			}
			.onAppear {
				manager.start()
			}
		}
	}

	@ViewBuilder
	private var inputBar: some View {
		if manager.isTyping {
			EmptyView()
		} else {
			switch manager.currentInputType {
			case .text:
				HStack(spacing: 12) {
					// TODO: Dynamic helper text
					TextField("Type your response...", text: $textInput, axis: .vertical)
//						.textFieldStyle(.roundedBorder)
						.padding(.horizontal, 20)
						.background(.ultraThinMaterial)
						.lineLimit(1...4)
						.focused($isTextFieldFocused)
						.onSubmit { sendText() }

					Button {
						sendText()
					} label: {
						Image(systemName: "arrow.up.circle.fill")
							.font(.title)
							.foregroundStyle(textInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Theme.userBubbleBackground)
					}
					.disabled(textInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
				}
				.padding()
				.onAppear {
					// TODO: Fix the animation here
					withAnimation(.spring) {
						isTextFieldFocused = true
					}
				}

			case .slider:
				VStack(spacing: 8) {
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
					HStack {
						Text("Intensity: \(Int(sliderValue))")
							.font(.subheadline)
							.foregroundStyle(.secondary)
						Spacer()
						Button("Confirm") {
							manager.handleResponse("\(Int(sliderValue))")
						}
						.buttonStyle(.borderedProminent)
						.tint(Theme.userBubbleBackground.gradient)
					}
				}
				.padding()

			case .yesNo:
				HStack(spacing: 16) {
					Button {
						manager.handleResponse("Yes")
					} label: {
						Text("Yes")
							.frame(maxWidth: .infinity)
					}
					.buttonStyle(.borderedProminent)
					.tint(Theme.userBubbleBackground.gradient)

					Button {
						manager.handleResponse("No")
					} label: {
						Text("No")
							.frame(maxWidth: .infinity)
					}
					.buttonStyle(.bordered)
				}
				.padding()

			case .reflectionPrompt:
					// TODO: Back to the journal view after clicking continue
				Button {
					manager.handleResponse("Continue")
				} label: {
					Text("Continue")
						.frame(maxWidth: .infinity)
				}
				.buttonStyle(.borderedProminent)
				.tint(Theme.userBubbleBackground.gradient)
				.padding()

			case .none:
				EmptyView()
			}
		}
	}

	private func sendText() {
		let trimmed = textInput.trimmingCharacters(in: .whitespacesAndNewlines)
		guard !trimmed.isEmpty else { return }
		manager.handleResponse(trimmed)
		textInput = ""
	}
}