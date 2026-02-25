//
//  BouncingDotsView.swift
//  ScrollViewPractice
//
//  Created by Stephen Brundage on 2/23/26.
//

import SwiftUI

struct BouncingDotsView: View {
    @State private var dotOffsets: [CGFloat] = [0, 0, 0]

    var body: some View {
        HStack(spacing: 2) {
            Text("Getting response")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            ForEach(0..<3, id: \.self) { index in
                Text(".")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(.secondary)
                    .offset(y: dotOffsets[index])
            }
        }
        .onAppear {
            for index in 0..<3 {
                withAnimation(
                    .easeInOut(duration: 0.6)
                    .repeatForever(autoreverses: true)
                    .delay(Double(index) * 0.25)
                ) {
                    dotOffsets[index] = -4
                }
            }
        }
    }
}

#Preview {
    BouncingDotsView()
}
