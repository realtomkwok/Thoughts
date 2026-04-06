//
//  MainTabView.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftData
import SwiftUI

enum AppTab: CaseIterable {
	case thoughts
	case insights

	var labelText: String {
		switch self {
		case .thoughts: "Thoughts"
		case .insights: "Insights"
		}
	}

	@ViewBuilder
	var view: some View {
		switch self {
		case .thoughts: JournalView()
		case .insights: InsightsView()
		}
	}

	var labelIcon: String {
		switch self {
		case .thoughts: "quote.bubble"
		case .insights: "chart.pie"
		}
	}
}

struct MainTabView: View {

	@State var selectedTab: AppTab = .thoughts

	var body: some View {
		TabView(selection: $selectedTab) {
			ForEach(AppTab.allCases, id: \.self) { tab in
				Tab(
					tab.labelText,
					systemImage: tab.labelIcon,
					value: tab
				) {
					tab.view
				}
			}
		}
		.fontDesign(.rounded)
		.tint(Theme.userBubbleBackground)
	}
}

#Preview {
	MainTabView()
		.modelContainer(for: ThoughtRecord.self, inMemory: true)
}
