//
//  SettingStore.swift
//  Donmani
//
//  Created by 문종식 on 6/2/25.
//

import Foundation
import ComposableArchitecture
import DesignSystem
import Networking
import Domain

@Reducer
struct SettingStore {
    
    struct Context {
        let userName: String
    }
    
    // MARK: - State
    @ObservableState
    struct State {
        var userName: String
        var webURLString: String?
        
        var isPresentingRecordGuideView = false
        var isPresentingEditNameView = false
        
        var editUserName: String = ""
        var isSavingUserName = false
        
        var isNotificationEnabled = false
        var isNoticeNotRead = false
        var isDecorationNotRead = false
        var isLoading = false
        
        var toastType: ToastType = .none
        
        /// 편집 중인 이름을 저장할 수 있는지 여부
        var isSaveEnabled: Bool {
            (Self.minUserNameLength...Self.maxUserNameLength).contains(editUserName.count)
            && Self.isValidCharacters(editUserName)
            && !isSavingUserName
        }
        
        static let minUserNameLength = 2
        static let maxUserNameLength = 12
        
        /// 한글, 영문, 숫자, 띄어쓰기로만 이루어졌는지 확인합니다.
        static func isValidCharacters(_ userName: String) -> Bool {
            userName.range(of: "^[ㄱ-ㅎㅏ-ㅣ가-힣a-zA-Z0-9\\s]+$", options: .regularExpression) != nil
        }
        
        init(context: Context) {
            self.userName = context.userName
            self.webURLString = nil
        }
    }

    // MARK: - Action
    enum Action: BindableAction {
        case onAppear
        case scenePhaseActive
        case _updateNotificationPermissionStatus(Bool)
        case _updateNoticeStatus(isNotRead: Bool)
        case _updateDecorationStatus(isNotRead: Bool)
        
        case touchDecorationButton
        case touchNotificationButton
        case touchNoticeButton
        case touchFeedbackButton
        case touchPrivacyPolicyButton
        
        case touchRecordGuideButton
        case closeRecordGuideView
        
        case touchEditNameButton
        case closeEditNameView
        case validateEditUserName(previous: String)
        case touchSaveUserNameButton
        case didSaveUserName(String)
        case failedToSaveUserName
        
        case completeShowToast
        case failedToLoad
        
        case binding(BindingAction<State>)
        case delegate(Delegate)
        enum Delegate {
            case pushDecoration([Record], [RewardItemCategory: [Reward]], [Reward])
        }
    }
    
    private enum CancelID {
        case saveUserName
    }
    
    // MARK: - Dependency
    @Dependency(\.rewardRepository) var rewardRepository
    @Dependency(\.recordRepository) var recordRepository
    @Dependency(\.userRepository) var userRepository
    let notificationManager = NotificationManager()
    
    // MARK: - Reducer
    var body: some ReducerOf<Self> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .onAppear:
                GA.View(event: .setting).send()
                return .merge(
                    .run { send in
                        let status = await notificationManager.getNotificationPermissionStatus()
                        await send(._updateNotificationPermissionStatus(status == .authorized))
                    },
                    // 한쪽 조회가 실패해도 다른 쪽은 표시되도록 따로 조회합니다.
                    .run { send in
                        guard let isRead = try? await userRepository.getNoticeStatus() else { return }
                        await send(._updateNoticeStatus(isNotRead: !isRead))
                    },
                    .run { send in
                        guard let isNotRead = try? await userRepository.getRewardStatus() else { return }
                        await send(._updateDecorationStatus(isNotRead: isNotRead))
                    }
                )
                
            case .scenePhaseActive:
                return .run { send in
                    let isAuthorized = await notificationManager.getNotificationPermissionStatus() == .authorized
                    if isAuthorized {
                        notificationManager.registerForRemoteNotifications()
                    } else {
                        notificationManager.unregisterForRemoteNotifications()
                    }
                    await send(._updateNotificationPermissionStatus(isAuthorized))
                }
                
            case ._updateNotificationPermissionStatus(let isEnabled):
                state.isNotificationEnabled = isEnabled
                
            case ._updateNoticeStatus(let isNotRead):
                state.isNoticeNotRead = isNotRead
                
            case ._updateDecorationStatus(let isNotRead):
                state.isDecorationNotRead = isNotRead
                
            case .touchDecorationButton:
                guard !state.isLoading else { return .none }
                state.isLoading = true
                GA.Click(event: .settingCustomize).send()
                return .run { send in
                    let day: Day = .today
                    let records = recordRepository.loadRecords(year: day.year, month: day.month)
                    async let decorationItemTask = rewardRepository.getUserRewardItem()
                    async let currentDecorationItemTask = rewardRepository.getMonthlyRewardItem(year: day.year, month: day.month )
                    let (decorationItem, currentDecorationItem) = try await (decorationItemTask, currentDecorationItemTask)
                    await send(.delegate(.pushDecoration(records ?? [], decorationItem, currentDecorationItem)))
                } catch: { _, send in
                    await send(.failedToLoad)
                }
                
            case .failedToLoad:
                state.isLoading = false
                state.toastType = .splashNetworkError

            case .touchNotificationButton:
                GA.Click(event: .settingNotice).send()
                return .run { _ in
                    await notificationManager.openAppNotificationSettings()
                }

            case .touchNoticeButton:
                GA.Click(event: .settingNotice).send()
                state.webURLString = DURL.notice.urlString
                state.isNoticeNotRead = false
                return .run { _ in
                    // 읽음 처리에 실패하면 다음에 설정 화면에 들어올 때 다시 표시됩니다.
                    try? await userRepository.putNoticeStatus()
                }

            case .touchFeedbackButton:
                state.webURLString = DURL.feedback.urlString

            case .touchPrivacyPolicyButton:
                state.webURLString = DURL.privacyPolicy.urlString
                
            case .touchRecordGuideButton:
                GA.Click(event: .settingRules).send()
                state.isPresentingRecordGuideView = true
                
            case .closeRecordGuideView:
                state.isPresentingRecordGuideView = false
                
            case .touchEditNameButton:
                GA.Click(event: .settingNickname).send()
                state.editUserName = state.userName
                state.isPresentingEditNameView = true
                
            case .closeEditNameView:
                state.isPresentingEditNameView = false
                state.isSavingUserName = false
                return .cancel(id: CancelID.saveUserName)
                
            case .validateEditUserName(let previous):
                guard !state.editUserName.isEmpty else { return .none }
                if !State.isValidCharacters(state.editUserName) {
                    state.toastType = .specialCharactersNotAllowed
                    state.editUserName = previous
                } else if state.editUserName.count > State.maxUserNameLength {
                    state.toastType = .maxNicknameLengthExceeded
                    state.editUserName = previous
                }
                
            case .touchSaveUserNameButton:
                guard state.isSaveEnabled else { return .none }
                state.isSavingUserName = true
                let newUserName = state.editUserName
                return .run { send in
                    let user = try await userRepository.updateUserName(newUserName: newUserName)
                    await send(.didSaveUserName(user.userName))
                } catch: { _, send in
                    await send(.failedToSaveUserName)
                }
                .cancellable(id: CancelID.saveUserName)
                
            case .didSaveUserName(let userName):
                state.isSavingUserName = false
                state.userName = userName
                state.isPresentingEditNameView = false
                
            case .failedToSaveUserName:
                state.isSavingUserName = false
                state.toastType = .failedToSaveNickname
                
            case .completeShowToast:
                state.toastType = .none
                
            default:
                break
            }
            return .none
        }
    }
}
