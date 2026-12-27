//
//  ToastType.swift
//  Donmani
//
//  Created by 문종식 on 9/12/25.
//

import DesignSystem
import Domain

enum ToastType {
    case maxNicknameLengthExceeded
    case specialCharactersNotAllowed
    case failedToSaveNickname
    case failedToSaveRecord
    case successSaveDecoration
    case emptyRecordMonth
    case splashNetworkError
    case dailyFortuneNotice
    case none
    
    var title: String {
        switch self {
        case .maxNicknameLengthExceeded:
            "최대로 작성했어요"
        case .specialCharactersNotAllowed:
            "특수문자는 입력할 수 없어요"
        case .failedToSaveNickname:
            "닉네임을 저장하지 못했어요.\n잠시 후 다시 시도해 주세요."
        case .failedToSaveRecord:
            "기록을 저장하지 못했어요.\n잠시 후 다시 시도해 주세요."
        case .successSaveDecoration:
            "꾸미기를 반영했어요"
        case .emptyRecordMonth:
            "앗! 이달은 기록이 없어요"
        case .splashNetworkError:
            "별통이 데이터를 불러오지 못했어요.\n잠시 후 다시 시도해 주세요."
        case .dailyFortuneNotice:
            "매일 운세 알려줄게요!"
        case .none:
            ""
        }
    }
    
    var position: ToastPosition? {
        switch self {
        case .maxNicknameLengthExceeded, .specialCharactersNotAllowed, .failedToSaveNickname, .failedToSaveRecord, .emptyRecordMonth, .splashNetworkError:
                .bottom
        case .successSaveDecoration, .dailyFortuneNotice:
                .top
        case .none:
                nil
        }
    }
    
    var icon: DImageAsset? {
        switch self {
        case .maxNicknameLengthExceeded, .specialCharactersNotAllowed, .failedToSaveNickname, .failedToSaveRecord, .emptyRecordMonth, .splashNetworkError:
                .warning
        case .successSaveDecoration:
                .success
        case .none, .dailyFortuneNotice:
                nil
        }
    }
    
    var opacity: CGFloat {
        switch self {
        case .none: 0
        default: 1
        }
    }
    
    var offset: CGFloat {
        switch self {
        case .none: 0
        default: -4
        }
    }
}
