//
//  RewardReceiveView.swift
//  Donmani
//
//  Created by 문종식 on 5/19/25.
//

import SwiftUI
import ComposableArchitecture
import DesignSystem
import Lottie
import Domain

struct RewardReceiveView: View {
    @EnvironmentObject private var toastManager: ToastManager
    @Environment(\.dismiss) private var dismiss
    @Bindable var store: StoreOf<RewardReceiveStore>
    
    var body: some View {
        ZStack {
            VStack(alignment: .center, spacing: 0) {
                // Navigation Bar
                ZStack {
                    HStack {
                        DNavigationBarButton(.image(.arrowLeft)) {
                            store.send(.delegate(.popToRoot))
                        }
                        .opacity(store.isPresentingBackButton ? 1.0 : 0.0)
                        .animation(.easeInOut(duration: 0.3), value: store.isPresentingBackButton)
                        Spacer()
                        
                    }
                }
                .frame(height: .navigationBarHeight)
                .padding(.horizontal, .defaultLayoutPadding)
                
                if store.isPresentingRewardsBox {
                    ReadyToReceiveReward()
                }
                if store.isPresentingRewards {
                    RewardResultView()
                }
                
                DButton(
                    title: store.buttonTitle
                ) {
                    store.send(.touchNextButton)
                }
                .opacity(store.isPresentingBackButton ? 1.0 : 0.0)
                .animation(.easeInOut(duration: 0.3), value: store.isPresentingBackButton)
                .padding(.defaultLayoutPadding)
            }
            
            if store.isLoading {
                Color.black.opacity(0.1)
                    .ignoresSafeArea()
            }
        }
        .onAppear {
            GA.View(event: .reward).send()
        }
        .onChange(of: store.toastType) { _, type in
            toastManager.show(type)
            store.send(.completeShowToast)
        }
        .navigationBarBackButtonHidden()
        .background {
            GradientBackground()
        }
    }
}

#Preview {
    {
        let context = RewardReceiveStore.Context(rewardCount: 2)
        let state = DefaultStateFactory().makeRewardReceiveState(context: context)
        let store = DefaultStoreFactory().makeRewardReceiveStore(state: state)
        return RewardReceiveView(store: store)
    }()
}
