//
//  AmityGroupSettingPage.swift
//  AmityUIKit4
//

import SwiftUI
import AmitySDK
import Combine

// MARK: - ViewModel

@MainActor
final class AmityGroupSettingViewModel: ObservableObject {
    @Published var channel: AmityChannel?
    @Published var displayName: String = ""
    @Published var avatarURL: URL?
    @Published var canEditChannel: Bool = false   // EDIT_CHANNEL: profile / notifications / all members
    @Published var canMuteChannel: Bool = false   // MUTE_CHANNEL: member permissions tile
    @Published var canBanUser: Bool = false       // BAN_USER_FROM_CHANNEL: banned users tile
    @Published var isLoading: Bool = true
    @Published var isNotificationsEnabled: Bool = true
    @Published var isModerator: Bool = false      // role-native: gates only the last-moderator leave warning

    private let channelId: String
    private let channelManager = ChannelManager()
    private var channelToken: AmityNotificationToken?

    init(channelId: String) {
        self.channelId = channelId
        fetchPermissions()
    }

    private func fetchPermissions() {
        Task { [weak self] in
            guard let self else { return }
            async let editPermission = ChatPermissionChecker.hasPermission(.editChannel, channelId: channelId)
            async let mutePermission = ChatPermissionChecker.hasPermission(.muteChannel, channelId: channelId)
            async let banPermission  = ChatPermissionChecker.hasPermission(.banChannelUser, channelId: channelId)
            let (edit, mute, ban) = await (editPermission, mutePermission, banPermission)
            self.canEditChannel = edit
            self.canMuteChannel = mute
            self.canBanUser = ban
        }
    }

    deinit {
        channelToken?.invalidate()
        channelToken = nil
    }

    func loadChannelInfo() {
        let obj = channelManager.getChannel(channelId: channelId)
        channelToken = obj.observe { [weak self] obj, _ in
            guard let self, let ch = obj.snapshot else { return }
            self.channel = ch
            self.displayName = ch.displayName ?? ""
            self.avatarURL = ch.resolvedChannelAvatarURL(size: .medium)
            let roles = ch.currentMember?.roles ?? []
            self.isModerator = roles.contains("channel-moderator")
            self.isLoading = false
        }
        let channel = obj.snapshot
        channel?.subscribeEvent(completion: { isSuccess, _ in
            if !isSuccess {
                Log.chat.warning("Failed to subscribe to events for channel \(self.channelId)")
            }
        })
        loadNotificationStatus()
    }

    func loadNotificationStatus() {
        let manager = channelManager.notificationManager(channelId: channelId)
        Task {
            do {
                let settings = try await manager.getSettings()
                self.isNotificationsEnabled = settings.isEnabled
            } catch {
                self.isNotificationsEnabled = true
            }
        }
    }

    func leaveChannel() async throws {
        try await channelManager.leaveChannel(channelId: channelId)
    }
}

// MARK: - Page

public struct AmityGroupSettingPage: AmityPageView {
    @EnvironmentObject public var host: AmitySwiftUIHostWrapper

    public var id: PageId { .groupSettingPage }

    @StateObject private var viewModel: AmityGroupSettingViewModel
    @StateObject private var viewConfig: AmityViewConfigController
    @State private var activeAlert: GroupSettingAlert?
    private enum GroupSettingAlert: Identifiable {
        case leaveConfirm
        case lastModerator
        var id: Self { self }
    }
    @State private var toastMessage: String = ""
    @State private var showToast: Bool = false

    public init(channelId: String) {
        self._viewModel = StateObject(wrappedValue: AmityGroupSettingViewModel(channelId: channelId))
        self._viewConfig = StateObject(wrappedValue: AmityViewConfigController(pageId: .groupSettingPage))
    }

    public var body: some View {
        AmityModuleGateView(pageId: .groupSettingPage) { gatedBody }
            .updateTheme(with: viewConfig)
    }

    @ViewBuilder
    private var gatedBody: some View {
        VStack(spacing: 0) {
            navBar

            if viewModel.isLoading {
                Spacer()
                ProgressView()
                Spacer()
            } else {
                settingsList
            }
        }
        .background(Color(viewConfig.color(.surfacePageBackgroundDefault)).ignoresSafeArea())
        .navigationBarHidden(true)
        .showToast(isPresented: $showToast, style: .success, message: toastMessage, bottomPadding: 80)
        .onAppear { viewModel.loadChannelInfo() }
        .alert(item: $activeAlert) { alert in
            switch alert {
            case .leaveConfirm:
                return Alert(
                    title: Text(AmityLocalizedStringSet.Chat.GroupSetting.leaveTitle.localizedString),
                    message: Text(AmityLocalizedStringSet.Chat.GroupSetting.leaveGroupConfirm.localizedString),
                    primaryButton: .destructive(Text(AmityLocalizedStringSet.Chat.GroupSetting.leaveConfirm.localizedString)) {
                        Task {
                            do {
                                try await viewModel.leaveChannel()
                                let navVC = host.controller?.navigationController
                                // The setting page is always pushed on top of the group chat room
                                // (AmityGroupChatPage). On leaving, skip past the room to land on
                                // whatever presented it (the chat list) — independent of the host
                                // page type, so wrapped hosts (e.g. SampleApp's HostedChatHomePage)
                                // don't fall through to a single pop back to the chat room.
                                // If the room is the root of a stack that is itself presented (create-group
                                // fallback), there is nothing beneath it, so close the whole modal.
                                let roomIndex = navVC?.viewControllers.lastIndex(where: { $0 is AmitySwiftUIHostingController<AmityGroupChatPage> })
                                if let roomIndex, roomIndex > 0, let stack = navVC?.viewControllers {
                                    navVC?.popToViewController(stack[roomIndex - 1], animated: true)
                                } else if roomIndex == 0, navVC?.presentingViewController?.presentedViewController === navVC {
                                    navVC?.dismiss(animated: true)
                                } else {
                                    navVC?.popViewController(animated: true)
                                }
                                Toast.showToast(style: .success, message: AmityLocalizedStringSet.Chat.GroupSetting.toastLeft.localizedString)
                            } catch {
                                toastMessage = AmityLocalizedStringSet.Chat.GroupSetting.leaveFailed.localizedString
                                showToast = true
                            }
                        }
                    },
                    secondaryButton: .cancel()
                )
            case .lastModerator:
                return Alert(
                    title: Text(AmityLocalizedStringSet.Chat.GroupSetting.leaveLastModTitle.localizedString),
                    message: Text(AmityLocalizedStringSet.Chat.GroupSetting.leaveLastModMessage.localizedString),
                    primaryButton: .default(Text(AmityLocalizedStringSet.Chat.GroupSetting.promoteMemberCTA.localizedString)) {
                        guard let channel = viewModel.channel else { return }
                        let page = AmityGroupMemberListPage(channelId: channel.channelId)
                        let vc = AmitySwiftUIHostingController(rootView: page)
                        host.controller?.navigationController?.pushViewController(vc, animated: true)
                    },
                    secondaryButton: .cancel()
                )
            }
        }
    }

    // MARK: - Nav bar

    private var navBar: some View {
        ZStack {
            Text(viewModel.displayName)
                .applyTextStyle(.titleBold(Color(viewConfig.color(.textSheetsHeaderTitleDefault))))
                .lineLimit(1)
                .padding(.horizontal, 56)
                .frame(maxWidth: .infinity)

            HStack {
                Button {
                    host.controller?.navigationController?.popViewController(animated: true)
                } label: {
                    Image(AmityIcon.DesignSystem.chevronLeft.imageResource)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(Color(viewConfig.color(.iconIconButtonGhostSecondaryDefault)))
                        .frame(width: 24, height: 24)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)

                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
        .background(Color(viewConfig.color(.surfaceSheetsBackgroundGeneral)))
    }

    // MARK: - Settings list

    private var settingsList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                AsyncImage(placeholderView: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color(viewConfig.color(.surfaceAvatarProfileDefault)))
                        Image(AmityIcon.DesignSystem.commentsAltS.imageResource)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(Color(viewConfig.color(.iconAvatarDefault)))
                            .frame(width: 48, height: 48)
                    }
                }, url: viewModel.avatarURL)
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .frame(width: 120, height: 120)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 40)

                if viewModel.canEditChannel || viewModel.canMuteChannel || viewModel.canBanUser {
                    sectionHeader(AmityLocalizedStringSet.Chat.GroupSetting.sectionGroup.localizedString)

                    if viewModel.canEditChannel {
                        settingTile(id: AccessibilityID.Chat.GroupSetting.profile, icon: AmityIcon.DesignSystem.penS.imageResource, title: AmityLocalizedStringSet.Chat.GroupSetting.tileProfile.localizedString) {
                            guard let channel = viewModel.channel else { return }
                            let page = AmityEditGroupProfilePage(channelId: channel.channelId, displayName: viewModel.displayName, avatarURL: viewModel.avatarURL)
                            let vc = AmitySwiftUIHostingController(rootView: page)
                            host.controller?.navigationController?.pushViewController(vc, animated: true)
                        }
                        settingTile(id: AccessibilityID.Chat.GroupSetting.notifications, icon: AmityIcon.DesignSystem.bellS.imageResource, title: AmityLocalizedStringSet.Chat.GroupSetting.tileNotifications.localizedString, trailing: notificationModeLabel()) {
                            guard let channel = viewModel.channel else { return }
                            let page = AmityEditGroupNotificationPage(channelId: channel.channelId, currentMode: channel.notificationMode.rawValue)
                            let vc = AmitySwiftUIHostingController(rootView: page)
                            host.controller?.navigationController?.pushViewController(vc, animated: true)
                        }
                    }

                    if viewModel.canMuteChannel {
                        settingTile(id: AccessibilityID.Chat.GroupSetting.memberPermissions, icon: AmityIcon.DesignSystem.userLockS.imageResource, title: AmityLocalizedStringSet.Chat.GroupSetting.tilePermissions.localizedString) {
                            guard let channel = viewModel.channel else { return }
                            let page = AmityEditGroupMemberPermissionsPage(channelId: channel.channelId, isMuted: channel.isMuted)
                            let vc = AmitySwiftUIHostingController(rootView: page)
                            host.controller?.navigationController?.pushViewController(vc, animated: true)
                        }
                    }

                    if viewModel.canEditChannel {
                        settingTile(id: AccessibilityID.Chat.GroupSetting.allMembers, icon: AmityIcon.DesignSystem.userGroupS.imageResource, title: AmityLocalizedStringSet.Chat.GroupSetting.tileAllMembers.localizedString) {
                            guard let channel = viewModel.channel else { return }
                            let page = AmityGroupMemberListPage(channelId: channel.channelId)
                            let vc = AmitySwiftUIHostingController(rootView: page)
                            host.controller?.navigationController?.pushViewController(vc, animated: true)
                        }
                    }

                    if viewModel.canBanUser {
                        settingTile(id: AccessibilityID.Chat.GroupSetting.bannedUsers, icon: AmityIcon.DesignSystem.banS.imageResource, title: AmityLocalizedStringSet.Chat.GroupSetting.tileBanned.localizedString) {
                            guard let channel = viewModel.channel else { return }
                            let page = AmityBannedGroupMemberListPage(channelId: channel.channelId)
                            let vc = AmitySwiftUIHostingController(rootView: page)
                            host.controller?.navigationController?.pushViewController(vc, animated: true)
                        }
                    }

                    AmityDivider(variant: .post, viewConfig: viewConfig)
                    Spacer().frame(height: 24)
                }

                // Preferences + Leave — available to every member.
                sectionHeader(AmityLocalizedStringSet.Chat.GroupSetting.sectionPreferences.localizedString)
                settingTile(
                    id: AccessibilityID.Chat.GroupSetting.myNotifications,
                    icon: AmityIcon.DesignSystem.bellS.imageResource,
                    title: AmityLocalizedStringSet.Chat.GroupSetting.tileMyNotifications.localizedString,
                    trailing: viewModel.isNotificationsEnabled ? AmityLocalizedStringSet.Chat.GroupSetting.toggleOn.localizedString : AmityLocalizedStringSet.Chat.GroupSetting.toggleOff.localizedString
                ) {
                    guard let channel = viewModel.channel else { return }
                    let page = AmityGroupNotificationPreferencePage(channelId: channel.channelId, isSilentByModerator: channel.notificationMode == .silent)
                    let vc = AmitySwiftUIHostingController(rootView: page)
                    host.controller?.navigationController?.pushViewController(vc, animated: true)
                }

                Spacer().frame(height: 16)

                Button {
                    if viewModel.isModerator,
                       let count = viewModel.channel?.moderatorCount,
                       count <= 1 {
                        activeAlert = .lastModerator
                    } else {
                        activeAlert = .leaveConfirm
                    }
                } label: {
                    Text(AmityLocalizedStringSet.Chat.GroupSetting.leaveButton.localizedString)
                        .applyTextStyle(.bodyBold(Color(viewConfig.color(.textListHeaderDestructiveDefault))))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(AccessibilityID.Chat.GroupSetting.leaveButton)
            }
            .padding(16)
        }
        .background(Color(viewConfig.color(.surfacePageBackgroundDefault)))
    }

    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .applyTextStyle(.titleBold(Color(viewConfig.color(.textListHeaderDefaultDefault))))
            Spacer()
        }
        .padding(.bottom, 4)
    }

    private func settingTile(id: String, icon: ImageResource, title: String, trailing: String = "", action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(viewConfig.color(.surfaceFeaturedIconTinted)))
                        .frame(width: 32, height: 32)
                    Image(icon)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundColor(Color(viewConfig.color(.iconFeaturedIconTinted)))
                }

                Text(title)
                    .applyTextStyle(.body(Color(viewConfig.color(.textListHeaderDefaultDefault))))

                Spacer()

                if !trailing.isEmpty {
                    Text(trailing)
                        .applyTextStyle(.body(Color(viewConfig.color(.textListTrailingTextGeneral))))
                }

                Image(AmityIcon.DesignSystem.chevronRight.imageResource)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(Color(viewConfig.color(.iconListLeadingDefaultDefault)))
                    .frame(width: 24, height: 24)
            }
            .padding(.vertical, 16)
            .background(Color(viewConfig.color(.surfaceListDefaultDefault)))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id)
    }

    private func notificationModeLabel() -> String {
        guard let ch = viewModel.channel else { return AmityLocalizedStringSet.Chat.GroupSetting.notifModeDefault.localizedString }
        switch ch.notificationMode {
        case .silent:
            return AmityLocalizedStringSet.Chat.GroupSetting.notifModeSilent.localizedString
        case .subscribe:
            return AmityLocalizedStringSet.Chat.GroupSetting.notifModeSubscribe.localizedString
        default:
            return AmityLocalizedStringSet.Chat.GroupSetting.notifModeDefault.localizedString
        }
    }
}
