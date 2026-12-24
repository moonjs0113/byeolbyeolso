//
//  RewardStartView.swift
//  Donmani
//
//  Created by 문종식 on 5/18/25.
//

import SwiftUI
import ComposableArchitecture
import DesignSystem
import Networking
import Domain

struct RewardStartView: View {
    @EnvironmentObject private var toastManager: ToastManager
    @Environment(\.dismiss) private var dismiss
    @Bindable var store: StoreOf<RewardStartStore>
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                DNavigationBar(
                    leading: {
                        DNavigationBarButton(.image(.arrowLeft)) {
                            dismiss()
                        }
                    }
                )
                
                ZStack {
                    FeedbackStartView()
                    if let feedbackCard = store.feedbackCard {
                        VStack {
                            FeedbackTitleView(feedbackCard: feedbackCard)
                                .padding(.defaultLayoutPadding)
                            Spacer()
                            FeedbackCardView(feedbackCard: feedbackCard)
                                .onAppear {
                                    GA.View(event: .feedback).send()
                                }
                            Spacer()
                        }
                    }
                    
                    if !store.isEnabledButton && !store.isFullReward {
                        VStack {
                            Spacer()
                            HStack(spacing: 4) {
                                DImage(DImageAsset.starShape)
                                    .resizable()
                                    .renderingMode(.template)
                                    .aspectRatio(contentMode: .fit)
                                    .foregroundStyle(ColorPalette.Secondary.purpleBlue90)
                                    .frame(width: 22)
                                DText("내일 다시 만나요!", style: .b2, weight: .semibold, color: ColorPalette.Secondary.purpleBlue90)
                            }
                        }
                    }
                }
                
                if store.isFullReward {
                    VStack(spacing: 10) {
                        DButton(title: "후기 알려주기") {
                            store.send(.touchReviewButton)
                        }
                        .padding(.horizontal, .defaultLayoutPadding)
                        
                        Button {
                            store.send(.touchDecorationButton)
                        } label: {
                            ZStack {
                                RoundedRectangle(
                                    cornerRadius: .s5,
                                    style: .continuous
                                )
                                .fill(ColorPalette.Primary.deepBlue50)
                                DText("받은 선물 꾸며보기", style: .h3, weight: .bold, color: .white)
                            }
                        }
                        .frame(height: 58)
                        .padding(.horizontal, .defaultLayoutPadding)
                        .padding(.bottom, .defaultLayoutPadding / 2)
                    }
                } else {
                    DButton(
                        title: store.buttonTitle,
                        isEnabled: store.isEnabledButton
                    ) {
                        store.send(.touchNextButton)
                    }
                    .padding(.defaultLayoutPadding)
                    .opacity(store.isPresentingButton ? 1 : 0)
                    .animation(
                        .easeInOut(duration: 0.6),
                        value: store.isPresentingButton
                    )
                }
            }
            
            if store.isPresentingGuideBottomSheet {
                RewardGuideBottomSheet()
            }
            
            if store.isLoading {
                Color.black.opacity(0.1)
                    .ignoresSafeArea()
            }
        }
        .webSheet(url: $store.webURLString)
        .onAppear {
            store.send(.toggleGuideBottomSheet)
            GA.View(event: .received).send()
        }
        .onChange(of: store.toastType) { _, type in
            toastManager.show(type)
            store.send(.completeShowToast)
        }
        .navigationBarBackButtonHidden()
        .background {
            RewardBackground()
                .ignoresSafeArea()
                .padding(-10)
        }
    }
    
    func RewardBackground() -> some View {
        ZStack {
            VStack {
                DImage(DImageAsset.rewardBackground)
                    .resizable()
                    .scaledToFill()
                Spacer()
            }
        }
    }
}

#Preview {
    {
        let context = RewardStartStore.Context(recordCount: 2, isNotOpened: true, userName: "", writableDay: .both)
        let state = DefaultStateFactory().makeRewardStartState(context: context)
        let store = DefaultStoreFactory().makeRewardStartStore(state: state)
        return RewardStartView(store: store)
    }()
}

#Preview {
    {
        let context = RewardStartStore.Context(recordCount: 1, isNotOpened: true, userName: "", writableDay: .both)
        let state = DefaultStateFactory().makeRewardStartState(context: context)
        let store = DefaultStoreFactory().makeRewardStartStore(state: state)
        return RewardStartView(store: store)
    }()
}

#Preview {
    {
        let context = RewardStartStore.Context(recordCount: 0, isNotOpened: false, userName: "", writableDay: .both)
        let state = DefaultStateFactory().makeRewardStartState(context: context)
        let store = DefaultStoreFactory().makeRewardStartStore(state: state)
        return RewardStartView(store: store)
    }()
}

