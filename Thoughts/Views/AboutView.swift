//
//  AboutView.swift
//  Thoughts
//
//  Created by Tom Kwok on 4/4/2026.
//

import SwiftUI

struct AboutView: View {
	private var appVersion: String {
		Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
			?? "1.0"
	}

	private var buildNumber: String {
		Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
	}

	var body: some View {
		List {
			Section {
				VStack(spacing: 8) {
					Image(systemName: "brain.head.profile")
						.font(.system(size: 48))
						.foregroundStyle(.tint)
					Text("Thoughts")
						.font(.title2.bold())
					Text("Version \(appVersion) (\(buildNumber))")
						.font(.caption)
						.foregroundStyle(.secondary)
				}
				.frame(maxWidth: .infinity)
				.padding(.vertical)
				.listRowBackground(Color.clear)
			}

			Section {
				Text(
					"Thoughts is a guided journaling app that helps you recognise thinking traps and reframe automatic thoughts using Cognitive Behavioural Therapy (CBT) techniques."
				)
				.font(.subheadline)
				.foregroundStyle(.secondary)
			}

			Section("Acknowledgements") {
				Text(
					"""
					The Cognitive Flexibility exercise in this app is adapted from "Example Form 8.1: Practicing Cognitive Flexibility" in Unified Protocol for Transdiagnostic Treatment of Emotional Disorders: Workbook (2nd ed.) by David H. Barlow, Todd J. Farchione, Shannon Sauer-Zavala, Heather Murray Latin, Kristen K. Ellard, Jacqueline R. Bullis, Kate H. Bentley, Hannah T. Boettcher, and Clair Cassiello-Robbins. Copyright © 2018 Oxford University Press. All rights reserved.
					"""
				)
				.font(.subheadline)
				.foregroundStyle(.secondary)
			}
		}
		.navigationTitle("About")
		.navigationBarTitleDisplayMode(.inline)
	}
}

#Preview {
	NavigationStack {
		AboutView()
	}
}
