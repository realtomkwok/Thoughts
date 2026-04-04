//
//  MainTabView.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftData
import SwiftUI

struct MainTabView: View {
	var body: some View {
		TabView {
			Tab("Thoughts", systemImage: "book") {
				JournalView()
			}
			Tab("Insights", systemImage: "chart.bar") {
				InsightsView()
			}
		}
		.fontDesign(.rounded)
	}
}

#Preview {
	MainTabView()
		.modelContainer(for: ThoughtRecord.self, inMemory: true)
}
