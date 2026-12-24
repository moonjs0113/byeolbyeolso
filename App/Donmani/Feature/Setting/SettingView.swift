//
//  SettingView.swift
//  Donmani
//
//  Created by 문종식 on 2/3/25.
//

import SwiftUI
import Networking
import ComposableArchitecture
import DesignSystem
import Domain

struct SettingView: View {
    enum Menutype {
        case decoration
        case notification
        case notice
        case recordGuide
        case feedback
        case privacyPolicy
        
        var title: String {
            switch self {
            case .decoration:
                "꾸미기"
            case .notification:
                "앱 푸시 알림"
            case .notice:
                "공지사항"
            case .recordGuide:
                "별별소 기록 규칙"
            case .feedback:
                "별별소에게 부탁하기"
            case .privacyPolicy:
                "개인정보 처리방침"
            }
        }
    }
    
    @EnvironmentObject var toastManager: ToastManager
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dismiss) private var dismiss
    @StateObject var keyboard = KeyboardResponder()
    @Bindable var store: StoreOf<SettingStore>
    
    let width = UIScreen.main.bounds.width
    @FocusState var isFocusToTextField: Bool
    
    var body: some View {
        ZStack {
            ScrollView {
                ZStack {
                    VStack(
                        alignment: .center,
                        spacing: .defaultLayoutPadding / 2
                    ) {
                        DNavigationBar(
                            leading: {
                                DNavigationBarButton(.image(.arrowLeft)) {
                                    dismiss()
                                }
                            },
                            title: {
                                DText("설정", style: .b1, weight: .semibold, color: .white)
                            }
                        )
                        
                        VStack(alignment: .center, spacing: 12) {
                            DImage(DImageAsset.profile)
                                .resizable()
                                .aspectRatio(1, contentMode: .fit)
                                .frame(width: 100, height: 100)
                            HStack(spacing: 6) {
                                Button {
                                    store.send(.touchEditNameButton)
                                    isFocusToTextField = true
                                } label: {
                                    DText(store.userName, style: .b1, weight: .semibold, color: .white)
                                    DImage(DImageAsset.edit)
                                        .resizable()
                                        .aspectRatio(1, contentMode: .fit)
                                        .frame(width: .s4, height: .s4)
                                }
                            }
                        }
                        .padding(.vertical, .defaultLayoutPadding)
                        
                        BannerAdView(width: .adScreenWidth)
                        
                        VStack(alignment: .leading, spacing: 0) {
                            MenuButton(type: .decoration) {
                                store.send(.touchDecorationButton)
                            }
                            MenuButton(type: .notification) {
                                store.send(.touchNotificationButton)
                            }
                            MenuButton(type: .notice) {
                                store.send(.touchNoticeButton)
                            }
                            MenuButton(type: .recordGuide) {
                                store.send(.touchRecordGuideButton)
                            }
                            
                            MenuButton(type: .feedback) {
                                store.send(.touchFeedbackButton)
                            }
                            
                            MenuButton(type: .privacyPolicy) {
                                store.send(.touchPrivacyPolicyButton)
                            }
                        }
                        Spacer()
                    }
                }
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .webSheet(url: $store.webURLString)
                .onChange(of: scenePhase) { oldPhase, newPhase  in
                    if newPhase == .active {
                        store.send(.scenePhaseActive)
                    }
                }
                .onAppear() {
                    store.send(.onAppear)
                }
                .onChange(of: store.toastType) { _, type in
                    toastManager.show(type)
                    store.send(.completeShowToast)
                }
                .navigationBarBackButtonHidden()
            }
            .scrollBounceBehavior(.basedOnSize)
            .background {
                GradientBackground()
            }
            if store.isPresentingEditNameView {
                EditNameView()
                    .padding(.bottom, keyboard.currentHeight)
                    .animation(.easeOut(duration: 0.3), value: keyboard.currentHeight)
                    .ignoresSafeArea(.keyboard, edges: .bottom)
                    .ignoresSafeArea(.all, edges: .bottom)
                    .onDisappear {
                        UINavigationController.isBlockSwipe = false
                    }
            }
            if store.isPresentingRecordGuideView {
                RecordGuideView()
                    .onDisappear {
                        UINavigationController.isBlockSwipe = false
                    }
            }
            if store.isLoading {
                Color.black.opacity(0.1)
                    .ignoresSafeArea()
            }
        }
        .ignoresSafeArea(.keyboard)
    }
    
    private func MenuButton(
        type: Menutype,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            action()
        } label: {
            ZStack {
                HStack(spacing: 4) {
                    DText(type.title, style: .b1, weight: .bold, color: .white)
                    if type == .notice {
                        HStack(alignment: .top) {
                            Circle()
                                .fill(ColorPalette.Semantic.noticeDot)
                                .frame(width: 6, height: 6)
                                .padding(.bottom, 18)
                        }
                        .opacity(store.isNoticeNotRead ? 1 : 0)
                    }
                    
                    if type == .decoration {
                        HStack(alignment: .top) {
                            Circle()
                                .fill(ColorPalette.Semantic.noticeDot)
                                .frame(width: 6, height: 6)
                                .padding(.bottom, 18)
                        }
                        .opacity(store.isDecorationNotRead ? 1 : 0)
                    }
                    
                    Spacer()
                }
                .frame(width: width - .defaultLayoutPadding * 2, alignment: .leading)
                .padding(.horizontal, .defaultLayoutPadding)
                .padding(.vertical, 18)
                HStack {
                    Spacer()
                    if type == .notification {
                        DToggle(isOn: $store.isNotificationEnabled)
                    }
                }
                .padding(.horizontal, .defaultLayoutPadding)
            }
        }
    }
}

#Preview {
    SettingView(
        store: DefaultStoreFactory().makeSettingStore(
            state: DefaultStateFactory().makeSettingState(
                context: SettingStore.Context(userName: "닉네임")
            )
        )
    )
}
