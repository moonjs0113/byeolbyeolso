//
//  GradientBackground.swift
//  DesignSystem
//
//  Created by 문종식 on 2/1/25.
//

import SwiftUI

public struct GradientBackground: View {
    let colors: [Color]

    public init(colors: [Color] = [
        ColorPalette.Primary.deepBlue30,
        ColorPalette.Primary.deepBlue50
    ]) {
        self.colors = colors
    }

    public var body: some View {
        ZStack {
            LinearGradient(
                colors: colors,
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .padding(-1)
        }
    }
}

#Preview {
    GradientBackground()
}
