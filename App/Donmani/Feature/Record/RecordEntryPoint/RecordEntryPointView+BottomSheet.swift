//
//  RecordEntryPointView+BottomSheet.swift
//  Donmani
//
//  Created by 문종식 on 2/9/25.
//

import SwiftUI
import DesignSystem
import Domain

extension RecordEntryPointView {
    func CancelRecordConfirmView() -> some View {
        BottomSheetView(
            closeAction: { store.send(.dismissCancelRecordBottomSheet) }
        ) { dismissSheet in
            VStack(alignment: .leading, spacing: .s3) {
                VStack(alignment: .leading, spacing: 8) {
                    DText("다음에 기록할까요?", style: .h2, weight: .bold, color: ColorPalette.Neutral.gray99)
                    DText("지금까지 기록한 내용은 저장되지 않아요", style: .b2, weight: .regular, color: ColorPalette.Primary.deepBlue90)
                }
                
                HStack(spacing: 10) {
                    Button {
                        dismissSheet {
                            store.send(.dismissCancelRecordBottomSheet)
                        }
                    } label: {
                        ZStack {
                            RoundedRectangle(
                                cornerRadius: 16.0,
                                style: .continuous
                            )
                            .fill(ColorPalette.Primary.deepBlue50)
                            .frame(height: 58)
                            DText("계속하기", style: .h3, weight: .bold, color: .white)
                        }
                    }
                    
                    Button {
                        dismissSheet {
                            store.send(.cancelRecording)
                        }
                    } label: {
                        ZStack {
                            RoundedRectangle(
                                cornerRadius: 16.0,
                                style: .continuous
                            )
                            .fill(ColorPalette.Neutral.gray95)
                            .frame(height: 58)
                            DText("다음에 하기", style: .h3, weight: .bold, color: ColorPalette.Primary.deepBlue20)
                        }
                    }
                }
                .padding(.vertical, 8)
            }
        }
        .onAppear {
            UINavigationController.isBlockSwipe = true
        }
    }
    
    func RecordEmptyConfirmView() -> some View {
        BottomSheetView(
            closeAction: { store.send(.dismissEmptyRecordBottomSheet) }
        ) { dismissSheet in
            VStack(alignment: .leading, spacing: .s3) {
                VStack(alignment: .leading, spacing: 12) {
                    DText("정말 무소비 했나요?", style: .h2, weight: .bold, color: ColorPalette.Neutral.gray99)
                    DText("무소비는 하루 동안 한 번도 소비하지 않았을 때 선택해요.\n지금까지 기록한 내용이 있다면 모두 사라져요!", style: .b2, weight: .regular, color: ColorPalette.Primary.deepBlue90)
                        .lineSpacing(6)
                }
                HStack(spacing: 10) {
                    Button {
                        dismissSheet {
                            store.send(.dismissEmptyRecordBottomSheet)
                        }
                    } label: {
                        ZStack {
                            RoundedRectangle(
                                cornerRadius: 16.0,
                                style: .continuous
                            )
                            .fill(ColorPalette.Primary.deepBlue50)
                            .frame(height: 58)
                            DText("안했어요", style: .h3, weight: .bold, color: .white)
                        }
                    }
                    
                    Button {
                        dismissSheet {
                            store.send(.recordEmpty)
                        }
                    } label: {
                        ZStack {
                            RoundedRectangle(
                                cornerRadius: 16.0,
                                style: .continuous
                            )
                            .fill(ColorPalette.Neutral.gray95)
                            .frame(height: 58)
                            DText("했어요", style: .h3, weight: .bold, color: ColorPalette.Primary.deepBlue20)
                        }
                    }
                }
                .padding(.vertical, 10)
            }
        }
        .onAppear {
            UINavigationController.isBlockSwipe = true
        }
    }
}
