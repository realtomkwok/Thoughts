//
//  ContentView.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [ThoughtRecord]

	@State private var showEditorSheet: Bool = false

    var body: some View {
        NavigationSplitView {
            List {
                ForEach(items) { item in
                    NavigationLink {
						// View-only though entry
                        Text("Item at \(item.timestamp, format: Date.FormatStyle(date: .numeric, time: .standard))")
                    } label: {
                        Text(item.timestamp, format: Date.FormatStyle(date: .numeric, time: .standard))
                    }
                }
                .onDelete(perform: deleteItems)
            }
			.sheet(
				isPresented: $showEditorSheet,
				content: {ThoughtEditor(thought: nil)}
			)
            .toolbar {
				if items.count > 0 {
					ToolbarItem(placement: .navigationBarTrailing) {
						EditButton()
					}
				}
				ToolbarItem(placement: .bottomBar) {
					Button(action: {showEditorSheet.toggle()}) {
                        Label("Add Item", systemImage: "plus")
                    }
                }
            }
        } detail: {
            Text("Select an item")
        }
    }

    private func addItem() {
        withAnimation {
			let newItem = ThoughtRecord(
				timestamp: Date(),
				situationTrigger: "",
				automaticThoughts: "",
				physicalSensations: "",
				behaviouralResponse: "",
				isThinkingTrap: false,
				alternativeInterpretations: "",
				emotionIntensity: EmotionIntensity.medium
			)
            modelContext.insert(newItem)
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
    ContentView()
        .modelContainer(for: ThoughtRecord.self, inMemory: true)
}
