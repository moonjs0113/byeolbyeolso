//
//  LoadingOverlay.swift
//  Donmani
//
//  Created by 문종식 on 12/25/26.
//

import SwiftUI

/// 요청이 끝날 때까지 화면을 덮어 터치를 막는 로딩 뷰
///
/// 터치는 바로 막고, 인디케이터는 응답이 빠를 때 번쩍이지 않도록 잠시 뒤에 표시합니다.
struct LoadingOverlay: View {
    @State private var isIndicatorVisible = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(isIndicatorVisible ? 0.4 : 0.1)
                .ignoresSafeArea()
            if isIndicatorVisible {
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(.gray)
                    .scaleEffect(2.0)
            }
        }
        .task {
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.2)) {
                isIndicatorVisible = true
            }
        }
    }
}

#Preview {
    LoadingOverlay()
}
