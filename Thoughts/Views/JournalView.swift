//
//  ContentView.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftData
import SwiftUI

struct JournalView: View {
	@Environment(\.modelContext) private var modelContext
	@Query(
		filter: #Predicate<ThoughtRecord> { $0.isComplete },
		sort: \ThoughtRecord.createdAt,
		order: .reverse
	)
	private var items: [ThoughtRecord]

	@State private var showEntrySheet = false
	@State private var showAbout = false

	var body: some View {
		NavigationStack {
			Group {
				if items.isEmpty {
					ContentUnavailableView(
						"No entries yet",
						systemImage: "book.closed",
						description: Text(
							"Tap + to start your first thought record."
						)
					)
				} else {
					List {
						ForEach(items) { item in
							NavigationLink {
								ThoughtView(thought: item)
							} label: {
								HStack {
									VStack(alignment: .leading, spacing: 4) {
										Text(item.situationTrigger)
											.lineLimit(2)
											.font(.body)

										Text(
											item.createdAt,
											format: .dateTime.month().day()
												.hour().minute()
										)
										.font(.caption)
										.foregroundStyle(.secondary)
									}

									Spacer()

									if item.isThinkingTrap {
										Image(
											systemName:
												"exclamationmark.triangle.fill"
										)
										.foregroundStyle(.orange)
										.font(.caption)
									}
								}
							}
						}
						.onDelete(perform: deleteItems)
					}
				}
			}
			.navigationTitle("Thoughts")
			.toolbar {
				if !items.isEmpty {
					ToolbarItem(
						placement: .topBarLeading,
						content: { EditButton() }
					)

				}

				ToolbarItemGroup(placement: .secondaryAction) {
					Section {
						Button {
							// TODO: Export the entries
						} label: {
							Label("Export", systemImage: "square.and.arrow.up")
						}
					}
					Section {
						Button {
							// TODO: Settings page
						} label: {
							Label("Settings", systemImage: "gear")
						}

						Button {
							showAbout = true
						} label: {
							Label("About", systemImage: "info.circle")
						}
					}

				}

				ToolbarItem(placement: .primaryAction) {
					Button {
						showEntrySheet = true
					} label: {
						Label("New Thought", systemImage: "plus")
					}
				}
			}
			.sheet(isPresented: $showEntrySheet) {
				ChatEntryView()
			}
			.navigationDestination(isPresented: $showAbout) {
				AboutView()
			}
		}
	}

	private func deleteItems(offsets: IndexSet) {
		withAnimation {
			for index in offsets {
				modelContext.delete(items[index])
			}
		}
	}
}

#Preview {
	JournalView()
		.modelContainer(for: ThoughtRecord.self, inMemory: true)
}
