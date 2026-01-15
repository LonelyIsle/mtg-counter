//
//  HoldRepeatButton.swift
//  MTG Counter
//
//  Created by William Stewart on 1/4/26.
//

import SwiftUI
import UIKit

struct HoldRepeatButton: View {
    let title: String
    let onTap: () -> Void
    var repeatInterval: TimeInterval = 0.10
    var initialDelay: TimeInterval = 0.30

    @State private var isHolding = false
    @State private var timer: Timer?

    var body: some View {
        Button(action: {}) {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.primary)
                .frame(minWidth: 56, minHeight: 44)
                .background(Color(.tertiarySystemFill))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    guard !isHolding else { return }
                    isHolding = true
                    onTap()
                    UISelectionFeedbackGenerator().selectionChanged()

                    timer?.invalidate()
                    timer = Timer.scheduledTimer(withTimeInterval: initialDelay, repeats: false) { _ in
                        guard isHolding else { return }
                        timer?.invalidate()
                        timer = Timer.scheduledTimer(withTimeInterval: repeatInterval, repeats: true) { _ in
                            onTap()
                            UISelectionFeedbackGenerator().selectionChanged()
                        }
                    }
                }
                .onEnded { _ in stop() }
        )
        .onTapGesture {
            onTap()
            UISelectionFeedbackGenerator().selectionChanged()
        }
    }

    private func stop() {
        isHolding = false
        timer?.invalidate()
        timer = nil
    }
}
