//
//  BottomSheetView.swift
//  DesignSystem
//
//  Created by 문종식 on 2/8/25.
//

import SwiftUI
import UIKit

public struct BottomSheetView<Content: View>: View {
    private let isActiveClose: Bool
    private let closeAction: () -> Void
    private let addCancelButton: Bool
    private let content: (@escaping (@escaping () -> Void) -> Void) -> Content

    private var isShowCloseButton: Bool {
        isActiveClose && addCancelButton
    }

    @State private var isPresented = false

    public init(
        isActiveClose: Bool = true,
        closeAction: @escaping () -> Void,
        @ViewBuilder _ content: @escaping (@escaping (@escaping () -> Void) -> Void) -> Content
    ) {
        self.isActiveClose = isActiveClose
        self.closeAction = closeAction
        self.content = content
        self.addCancelButton = isActiveClose
    }

    public init(
        isActiveClose: Bool = true,
        addCancelButton: Bool,
        closeAction: @escaping () -> Void,
        @ViewBuilder _ content: @escaping (@escaping (@escaping () -> Void) -> Void) -> Content
    ) {
        self.isActiveClose = isActiveClose
        self.closeAction = closeAction
        self.content = content
        self.addCancelButton = addCancelButton
    }

    public var body: some View {
        ZStack {
            Color(.black)
                .opacity(isPresented ? 0.6 : 0)
                .onTapGesture {
                    if isActiveClose {
                        dismiss(nil)
                    }
                }
                .animation(.easeInOut(duration: 0.3), value: isPresented)
                .ignoresSafeArea()
            if isPresented {
                VStack {
                    Spacer(minLength: 10)
                    VStack(alignment: .leading) {
                        HStack {
                            Spacer()
                            if isShowCloseButton {
                                Button {
                                    dismiss(nil)
                                } label: {
                                    DImage(DImageAsset.closeCircle)
                                        .resizable()
                                        .frame(width: .s2, height: .s2)
                                }
                            }
                        }
                        .padding(.bottom, .s3)

                        content { action in
                            dismiss(action)
                        }
                    }
                    .padding(.defaultLayoutPadding)
                    .background {
                        ColorPalette.Primary.deepBlue60
                            .clipShape(
                                .rect(
                                    topLeadingRadius: .s1,
                                    bottomLeadingRadius: 0,
                                    bottomTrailingRadius: 0,
                                    topTrailingRadius: .s1,
                                    style: .continuous
                                )
                            )
                            .ignoresSafeArea(.all, edges: [.bottom, .horizontal])
                    }
                }
                .transition(.move(edge: .bottom))
                .animation(.easeOut(duration: 0.3), value: isPresented)
            }
        }
        .onAppear {
            withAnimation {
                isPresented.toggle()
            }
        }
    }

    private func dismiss(_ action: (() -> Void)?) {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        withAnimation {
            isPresented.toggle()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                if let action = action {
                    action()
                } else {
                    closeAction()
                }
            }
        }
    }
}

#Preview {
    BottomSheetView(closeAction: { }) { _ in
        DText("Bottom Sheet", style: .h1, weight: .bold, color: .white)
    }
}
