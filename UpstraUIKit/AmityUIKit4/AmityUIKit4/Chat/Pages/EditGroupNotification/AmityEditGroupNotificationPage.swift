//
//  AmityEditGroupNotificationPage.swift
//  AmityUIKit4
//

import SwiftUI
import AmitySDK

// MARK: - Notification Mode

enum GroupNotificationMode: String, CaseIterable {
    case defaultMode = "default"
    case silent = "silent"
    case subscribe = "subscribe"

    var displayTitle: String {
        switch self {
        case .defaultMode: return AmityLocalizedStringSet.Chat.EditGroupNotification.modeDefaultTitle.localizedString
        case .silent: return AmityLocalizedStringSet.Chat.EditGroupNotification.modeSilentTitle.localizedString
        case .subscribe: return AmityLocalizedStringSet.Chat.EditGroupNotification.modeSubscribeTitle.localizedString
        }
    }

    var displayDescription: String {
        switch self {
        case .defaultMode: return AmityLocalizedStringSet.Chat.EditGroupNotification.modeDefaultDescription.localizedString
        case .silent: return AmityLocalizedStringSet.Chat.EditGroupNotification.modeSilentDescription.localizedString
        case .subscribe: return AmityLocalizedStringSet.Chat.EditGroupNotification.modeSubscribeDescription.localizedString
        }
    }
}

// MARK: - Page

public struct AmityEditGroupNotificationPage: AmityPageView {
    @EnvironmentObject public var host: AmitySwiftUIHostWrapper

    public var id: PageId { .editGroupNotificationPage }

    private let channelId: String
    @State private var selectedMode: GroupNotificationMode
    private let originalMode: GroupNotificationMode
    @StateObject private var viewConfig: AmityViewConfigController
    @State private var isSaving = false
    @State private var toastMessage: String = ""
    @State private var showToast: Bool = false
    @State private var toastStyle: ToastStyle = .success

    public init(channelId: String, currentMode: String) {
        self.channelId = channelId
        let mode = GroupNotificationMode(rawValue: currentMode) ?? .defaultMode
        self._selectedMode = State(initialValue: mode)
        self.originalMode = mode
        self._viewConfig = StateObject(wrappedValue: AmityViewConfigController(pageId: .editGroupNotificationPage))
    }

    private var hasChanged: Bool { selectedMode != originalMode }

    public var body: some View {
        AmityModuleGateView(pageId: .editGroupNotificationPage) { gatedBody }
            .updateTheme(with: viewConfig)
    }

    @ViewBuilder
    private var gatedBody: some View {
        VStack(spacing: 0) {
            navBar

            ScrollView {
                VStack(spacing: 20) {
                    ForEach(GroupNotificationMode.allCases, id: \.rawValue) { mode in
                        notificationOption(mode)
                    }
                }
                .padding(16)
            }
        }
        .background(Color(viewConfig.color(.surfacePageBackgroundDefault)).ignoresSafeArea())
        .navigationBarHidden(true)
        .showToast(isPresented: $showToast, style: toastStyle, message: toastMessage, bottomPadding: 80)
    }

    private var navBar: some View {
        ZStack {
            Text(AmityLocalizedStringSet.Chat.EditGroupNotification.navbarTitle.localizedString)
                .applyTextStyle(.titleBold(Color(viewConfig.color(.textSheetsHeaderTitleDefault))))

            HStack(spacing: 0) {
                Button {
                    host.controller?.navigationController?.popViewController(animated: true)
                } label: {
                    Image(AmityIcon.DesignSystem.chevronLeft.imageResource)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(Color(viewConfig.color(.iconIconButtonGhostSecondaryDefault)))
                        .frame(width: 24, height: 24)
                }
                .buttonStyle(.plain)

                Spacer()

                Button {
                    Task { await save() }
                } label: {
                    if isSaving {
                        ProgressView().progressViewStyle(CircularProgressViewStyle()).scaleEffect(0.8)
                    } else {
                        Text(AmityLocalizedStringSet.Chat.EditGroupNotification.save.localizedString)
                            .applyTextStyle(.body(Color(viewConfig.color(hasChanged
                                             ? .textMainButtonDefaultGhostPrimaryEnabled
                                             : .textMainButtonDefaultGhostPrimaryDisabled))))
                    }
                }
                .buttonStyle(.plain)
                .disabled(!hasChanged || isSaving)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
        .background(Color(viewConfig.color(.surfaceSheetsBackgroundGeneral)))
    }

    private func notificationOption(_ mode: GroupNotificationMode) -> some View {
        Button { selectedMode = mode } label: {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(mode.displayTitle)
                        .applyTextStyle(.bodyBold(Color(viewConfig.color(.textListHeaderDefaultDefault))))
                    Text(mode.displayDescription)
                        .applyTextStyle(.caption(Color(viewConfig.color(.textListTextDescriptionDefaultDefault))))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                AmitySelection(variant: .radio,
                               isSelected: selectedMode == mode,
                               viewConfig: viewConfig) { _, _ in }
                    .allowsHitTesting(false)
                    .padding(.top, 2)
            }
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func save() async {
        isSaving = true
        defer { isSaving = false }

        let channelManager = ChannelManager()
        do {
            let sdkMode: AmityChannelNotificationMode
            switch selectedMode {
            case .silent: sdkMode = .silent
            case .subscribe: sdkMode = .subscribe
            case .defaultMode: sdkMode = .default
            }
            let options = AmityChannelUpdateOptions(channelId: channelId)
            options.setNotificationMode(sdkMode)
            try await channelManager.editChannel(with: options)

            host.controller?.navigationController?.popViewController(animated: true)
            Toast.showToast(style: .success,
                            message: AmityLocalizedStringSet.Chat.EditGroupNotification.toastSuccess.localizedString)
        } catch {
            toastStyle = .warning
            toastMessage = AmityLocalizedStringSet.Chat.EditGroupNotification.toastFailed.localizedString
            showToast = true
        }
    }
}
