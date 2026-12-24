//
//  AmityPostContentComponent.swift
//  AmityUIKit4
//
//  Created by Zay Yar Htun on 5/3/24.
//

import SwiftUI
import AmitySDK
import LinkPresentation
import SafariServices

public enum AmityPostContentComponentStyle {
    case feed
    case detail
}

public enum AmityPostCategory {
    case general
    // Note: Announcement & global featured post is similar. `announcement` is used in case of community feed whereas `global` is used for global feed.
    case announcement
    case global
    case pin
    case pinAndAnnouncement
}

public struct AmityPostContentComponent: AmityComponentView {
    
    @EnvironmentObject public var host: AmitySwiftUIHostWrapper
    
    public var pageId: PageId?
    
    public var id: ComponentId {
        .postContentComponent
    }
    
    public let post: AmityPostModel
    @StateObject private var viewConfig: AmityViewConfigController
    
    @StateObject private var viewModel = AmityPostContentComponentViewModel()
    @StateObject private var commentCoreViewModel: CommentCoreViewModel
    @State private var showReactionList: Bool = false
    @State private var showBottomSheet: Bool = false
    @State private var showEditAlert: Bool = false
    @State private var showShareSheet: Bool = false
    @State private var showShareBottomSheet: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    private let style: AmityPostContentComponentStyle
    private let category: AmityPostCategory
    private let hideMenuButton: Bool
    private let hideTarget: Bool
    private var onTapAction: ((AmityPostContentComponent.Context?) -> Void)?
    private let context: AmityPostContentComponent.Context?
    
    public init(post: AmityPost, style: AmityPostContentComponentStyle = .feed, category: AmityPostCategory = .general, hideTarget: Bool = false, hideMenuButton: Bool = false, onTapAction: ((AmityPostContentComponent.Context?) -> Void)? = nil, pageId: PageId? = nil) {
        self.post = AmityPostModel(post: post)
        self.style = style
        self.hideMenuButton = hideMenuButton
        self.hideTarget = hideTarget
        self.onTapAction = onTapAction
        self.pageId = pageId
        self.category = category
        self.context = nil
        self._commentCoreViewModel = StateObject(wrappedValue: CommentCoreViewModel(referenceId: post.postId, referenceType: .post, hideEmptyText: true, hideCommentButtons: false, communityId: post.targetCommunity?.communityId, loadComments: false, existingPost: post))
        self._viewConfig = StateObject(wrappedValue: AmityViewConfigController(pageId: pageId, componentId: .postContentComponent))
    }

    // Convenience Initializer. You can pass context to this component so that it can render the correct state. One usage of context is to show poll results when user taps on
    // see results button from Feed and we open post detail page with poll post results.
    public init(post: AmityPost, style: AmityPostContentComponentStyle = .feed, context: AmityPostContentComponent.Context, onTapAction: ((AmityPostContentComponent.Context?) -> Void)? = nil, pageId: PageId? = nil) {
        self.post = AmityPostModel(post: post)
        self.style = style
        self.hideMenuButton = context.hideMenuButton
        self.hideTarget = context.hidePostTarget
        self.onTapAction = onTapAction
        self.pageId = pageId
        self.category = context.category
        self.context = context
        self._commentCoreViewModel = StateObject(wrappedValue: CommentCoreViewModel(referenceId: post.postId, referenceType: .post, hideEmptyText: true, hideCommentButtons: false, communityId: post.targetCommunity?.communityId, loadComments: false, existingPost: post, event: context.event))
        self._viewConfig = StateObject(wrappedValue: AmityViewConfigController(pageId: pageId, componentId: .postContentComponent))
    }
    
    public var body: some View {
        VStack(spacing: 16) {
            postHeaderView(post)
            postContentView(post)
                .isHidden(viewConfig.isHidden(elementId: .postContent), remove: true)
            postProductCarouselView(post)
            postEngagementView(post)
            postEngagementActionView(post)
                .contentShape(Rectangle())
                .padding(.top, -4)
            postInlineCommentView(post)
        }
        .contentShape(Rectangle())
        .padding(.bottom, 12)
        .onTapGesture {
            let context = AmityPostContentComponent.Context(category: category, shouldHideTarget: hideTarget, shouldHideMenuButton: hideMenuButton)
            onTapAction?(context)
        }
        .background(Color(viewConfig.theme.backgroundColor))
        .updateTheme(with: viewConfig)
        .onAppear {
            viewModel.checkPermissions(post: post)
        }
    }
    
    @ViewBuilder
    private func postHeaderView(_ post: AmityPostModel) -> some View {
        
        VStack(alignment: .leading, spacing: 0) {
            
            let isBadgeVisible = category == .announcement || category == .global || category == .pinAndAnnouncement
            HStack {
                Text(AmityLocalizedStringSet.Social.featuredPostBadge.localizedString)
                    .applyTextStyle(.captionBold(Color(viewConfig.theme.secondaryColor)))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                
            }
            .background(Color(viewConfig.theme.baseColorShade4))
            .cornerRadius(5, corners: [.topRight, .bottomRight])
            .padding(.top, 8)
            .padding(.bottom, 2)
            .isHidden(!isBadgeVisible || viewConfig.isHidden(elementId: .announcementBadge))
            .accessibilityIdentifier(AccessibilityID.Social.PostContent.announcementBadge)
            
            HStack(spacing: 8) {
                AmityUserProfileImageView(displayName: post.postedUser?.displayName ?? AmityLocalizedStringSet.General.anonymous.localizedString, avatarURL: URL(string: post.postedUser?.avatarURL ?? ""))
                    .frame(size: CGSize(width: 32.0, height: 32.0))
                    .clipShape(Circle())
                    .padding(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                    .onTapGesture {
                        goToUserProfilePage(post.postedUserId)
                    }
                
                VStack(alignment: .leading, spacing: 3) {
                    // Title
                    HStack(spacing: 8) {
                        authorDisplayNameLabel
                            .layoutPriority(1)
                        
                        if let _ = post.targetCommunity, !hideTarget {
                            Image(AmityIcon.arrowIcon.getImageResource())
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(size: CGSize(width: 10, height: 10))
                            
                            communityNameLabel
                                .layoutPriority(1)
                        }
                        
                        // If user posts to his own feed, we hide this part
                        if post.postTargetType == .user && post.postedUserId != post.targetId && !hideTarget {
                            Image(AmityIcon.arrowIcon.getImageResource())
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(size: CGSize(width: 10, height: 10))
                            
                            targetUserNameLabel
                                .layoutPriority(1)
                        }
                    }
                    
                    // Moderator Badge
                    HStack(spacing: 4) {
                        let isEventPost = context?.isEventPost ?? false
                        let isEventHost = isEventPost && post.postedUserId == context?.event?.creator?.userId
                        let isModerator = post.isModerator && !viewConfig.isHidden(elementId: .moderatorBadge)
                        
                        if isEventHost || isModerator {
                            let icon = isEventHost ? AmityIcon.eventHostBadge.imageResource : viewConfig.getImage(elementId: .moderatorBadge, placeholder: "moderatorBadgeIcon")
                            let title = isEventHost ? AmityLocalizedStringSet.Social.livestreamHost.localizedString : viewConfig.getText(elementId: .moderatorBadge) ?? AmityLocalizedStringSet.General.moderator.localizedString
                            let isBadgeHidden = viewConfig.isHidden(elementId: .moderatorBadge)
                            
                            PostAuthorBadge(badgeType: isEventHost ? .host : .moderator, icon: icon, title: title)
                                .isHidden(isModerator && isBadgeHidden)

                            Text("•")
                                .applyTextStyle(.caption(Color(viewConfig.theme.baseColorShade1)))
                        }
                        
                        Text("\(post.timestamp)\(post.isEdited ? " \(AmityLocalizedStringSet.Comment.editedText.localizedString)" : "")")
                            .applyTextStyle(.caption(Color(viewConfig.theme.baseColorShade1)))
                            .isHidden(viewConfig.isHidden(elementId: .timestamp))
                            .accessibilityIdentifier(AccessibilityID.Social.PostContent.timestamp)
                    }
                }
                
                Spacer()
                
                let pinBadge = AmityIcon.getImageResource(named: viewConfig.getConfig(elementId: .pinBadge, key: "image", of: String.self) ?? "")
                Image(pinBadge)
                    .renderingMode(.template)
                    .scaledToFit()
                    .foregroundColor(Color(viewConfig.theme.primaryColor))
                    .frame(width: 20, height: 20)
                    .isHidden(!(category == .pin || category == .pinAndAnnouncement) || viewConfig.isHidden(elementId: .pinBadge))
                    .accessibilityIdentifier(AccessibilityID.Social.PostContent.pinBadge)
                
                if !hideMenuButton {
                    Button(action: {
                        showBottomSheet.toggle()
                    }, label: {
                        let menuIcon = AmityIcon.getImageResource(named: viewConfig.getConfig(elementId: .menuButton, key: "icon", of: String.self) ?? "")
                        Image(menuIcon)
                            .resizable()
                            .renderingMode(.template)
                            .foregroundColor(Color(viewConfig.theme.baseColor))
                            .frame(width: 24, height: 24)
                    })
                    .buttonStyle(PlainButtonStyle())
                    .accessibilityIdentifier(AccessibilityID.Social.PostMenu.button)
                    .isHidden(viewConfig.isHidden(elementId: .menuButton))
                    .bottomSheet(isShowing: $showBottomSheet, height: .contentSize, backgroundColor: Color(viewConfig.theme.backgroundColor)) {
                        PostBottomSheetView(isShown: $showBottomSheet, post: post, toastBottomPadding: 0) { postAction in
                            
                            switch postAction {
                            case .editPost:
                                showBottomSheet.toggle()
                                
                                // Dismiss bottomsheet
                                host.controller?.dismiss(animated: false)
                                
                                // Determine if we should show edit alert or go directly to edit screen
                                if category == .global
                                    && post.targetCommunity != nil
                                    && post.targetCommunity?.postSettings == .adminReviewPostRequired
                                    && !viewModel.canReviewPost {
                                    showEditAlert.toggle()
                                } else {
                                    showPostEditScreen()
                                }
                            case .closePoll, .deletePost:
                                break
                            case .reportPost:
                                // Dismiss toggle
                                showBottomSheet.toggle()

                                if let community = post.targetCommunity, !community.isJoined {
                                    Toast.showToast(style: .info, message: AmityLocalizedStringSet.Social.joinCommunityToast.localizedString)
                                    return
                                }
                                
                                AmityUserAction.perform {
                                    // Dismiss bottom sheet
                                    host.controller?.dismiss(animated: false)
                                    
                                    let postId = post.postId
                                    
                                    // Feed has no bottom bar for the toast to clear
                                    let page = AmityContentReportPage(type: .post(id: postId))
                                        .updateTheme(with: viewConfig)
                                    let vc = AmitySwiftUIHostingNavigationController(rootView: page)
                                    vc.isNavigationBarHidden = true
                                    self.host.controller?.present(vc, animated: true)
                                }
                            case .sharePost:
                                showShareSheet = true
                            }
                        }
                    }
                }
            }
            .padding(EdgeInsets(top: 8, leading: 12, bottom: 0, trailing: 12))
        }
        .alert(isPresented: $showEditAlert, content: {
            Alert(title: Text(AmityLocalizedStringSet.Social.featuredPostEditConfirmationTitle.localizedString), message: Text(AmityLocalizedStringSet.Social.featuredPostEditConfirmation.localizedString), primaryButton: .default(Text(AmityLocalizedStringSet.General.edit.localizedString), action: {
                self.showPostEditScreen()
            }), secondaryButton: .cancel(Text(AmityLocalizedStringSet.General.cancel.localizedString)))
        })
        // The post's menu, share and reaction sheets cover the feed, so its video stops underneath.
        .suspendsFeedAutoPlay(showBottomSheet || showShareSheet || showShareBottomSheet || showReactionList)
        .sheet(isPresented: $showShareSheet) {
            let shareLink = AmityUIKitManagerInternal.shared.generateShareableLink(for: .post, id: post.postId)
            ShareActivitySheetView(link: shareLink)
        }
    }
    
    private func showPostEditScreen() {
        let editOption = AmityPostComposerOptions.editOptions(mode: post.dataTypeInternal == .clip ? .editClip : .edit, post: post)
        let view = AmityPostComposerPage(options: editOption)
        let controller = AmitySwiftUIHostingController(rootView: view)
        
        let navigationController = UINavigationController(rootViewController: controller)
        navigationController.modalPresentationStyle = .fullScreen
        navigationController.navigationBar.isHidden = true
        host.controller?.present(navigationController, animated: true)
    }
    
    @ViewBuilder
    private func postContentView(_ post: AmityPostModel) -> some View {
        VStack(spacing: 16) {
            switch post.dataTypeInternal {
            case .text:
                postContentTextView()

                PreviewLinkView(post: post)

            case .event:
                // Event post: caption (title/text) + the embedded event card.
                // Tapping the caption opens the POST detail (the card below opens
                // the EVENT detail).
                postContentTextView()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        let context = Context(category: category, shouldHideTarget: hideTarget, shouldHideMenuButton: hideMenuButton)
                        onTapAction?(context)
                    }

                PostContentEventView(post: post) { event in
                    goToEventDetailPage(event)
                }

            case .image, .video:
                postContentTextView()
                
                PostContentMediaView(post: post, viewConfig: viewConfig, pageId: pageId)
                
            case .file:
                EmptyView()
                
            case .poll:
                postContentTextView()
                
                PostContentPollView(style: style, post: post, showPollResults: context?.showPollResults ?? false, isInPendingFeed: false) { actionType in
                    let context = Context(shouldShowPollResults: actionType == PollAction.viewDetailWithResults, category: category, shouldHideTarget: hideTarget, shouldHideMenuButton: hideMenuButton)
                    onTapAction?(context)
                }
                .isHidden(viewConfig.isHidden(elementId: .postPoll))
                
            case .liveStream:
                livestreamPostContentTextView()
                
                PostContentLiveStreamView(post: post, pageId: pageId)
                    .padding([.leading, .trailing, .top], -16)
                
            case .room:
                roomPostContentTextView()
                
                PostContentLiveStreamView(post: post, pageId: pageId)
                    .padding([.leading, .trailing, .top], -16)
                
            case .clip:
                postContentTextView()
                
                PostContentClipView(post: post)
                    .onTapGesture {
                        let context = Context(category: category, shouldHideTarget: hideTarget, shouldHideMenuButton: hideMenuButton, isClipPost: true)
                        onTapAction?(context)
                    }
                
            case .unknown:
                EmptyView()
            }
        }
        .padding([.leading, .trailing], 16)
        
    }
    
    
    @ViewBuilder
    private func postContentTextView() -> some View {
        if !post.title.isEmpty || !post.text.isEmpty {
            VStack(alignment: .leading, spacing: 16) {
                // Post title
                if !post.title.isEmpty {
                    Text(post.title)
                        .applyTextStyle(.titleBold(Color(viewConfig.theme.baseColor)))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Post text content
                if !post.text.isEmpty {
                    let tapActionContext = AmityPostContentComponent.Context(
                        category: category,
                        shouldHideTarget: hideTarget,
                        shouldHideMenuButton: hideMenuButton)
                    
                    ExpandableText(post.text,
                                   defaultAction: {onTapAction?(tapActionContext)},
                                   metadata: post.metadata,
                                   mentionees: post.mentionees,
                                   productTags: productTagsVisible ? post.textProductTags : nil,
                                   highlightedText: context?.searchKeyword,
                                   links: post.links,
                                   fadeTruncatedText: false,
                                   onTapMentionee: { userId in
                        goToUserProfilePage(userId)
                    }, onTapHashtag: { hashtag in
                        // \u{200E} make the hashtag text left to right in all languages
                        goToSearchPage("#\(hashtag)")
                    }, onTapProductTag: { productId in
                        openProductWebView(productId: productId)
                    })
                    .lineLimit(style == .detail ? 1000 : 8)
                    .moreButtonText(AmityLocalizedStringSet.Social.expandableTextSeeMore.localizedString)
                    .font(AmityTextStyle.body(.clear).getFont())
                    .foregroundColor(Color(viewConfig.theme.baseColor))
                    .attributedColor(UIColor.defaultAttributeColor(viewConfig: viewConfig, colorScheme: colorScheme))
                    .hightlightBgColor(UIColor.defaultAttributeColor(viewConfig: viewConfig, colorScheme: colorScheme).withAlphaComponent(0.1))
                    .hashtagColor(UIColor.defaultHashtagColor(viewConfig: viewConfig, colorScheme: colorScheme))
                    .moreButtonColor(Color(UIColor.defaultMoreButtonColor(viewConfig: viewConfig, colorScheme: colorScheme)))
                    .expandAnimation(.easeOut(duration: 0.25))
                    .lineSpacing(5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
    
    
    @ViewBuilder
    private func livestreamPostContentTextView() -> some View {
        if let livestream = post.liveStream {
            
            VStack(spacing: 0) {
                let title = livestream.title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                let description = livestream.streamDescription?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                
                if !title.isEmpty {
                    
                    if #available(iOS 15, *) {
                        let highlightedTitle = title.highlight(mentions: nil, highlightLink: true, highlightAttributes: [.foregroundColor: viewConfig.theme.primaryColor, .font: UIFont.systemFont(ofSize: AmityTextStyle.bodyBold(.white).getStyle().fontSize, weight: .semibold)])
                        Text(highlightedTitle)
                            .applyTextStyle(.bodyBold(Color(viewConfig.theme.baseColor)))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, description.isEmpty ? 16 : 20)
                        
                    } else {
                        Text(title)
                            .applyTextStyle(.bodyBold(Color(viewConfig.theme.baseColor)))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, description.isEmpty ? 16 : 20)
                    }
                }
                
                if !description.isEmpty {
                    ExpandableText(description, fadeTruncatedText: false)
                        .lineLimit(8)
                        .moreButtonText(AmityLocalizedStringSet.Social.expandableTextSeeMore.localizedString)
                        .font(AmityTextStyle.body(.clear).getFont())
                        .foregroundColor(Color(viewConfig.theme.baseColor))
                        .attributedColor(UIColor.defaultAttributeColor(viewConfig: viewConfig, colorScheme: colorScheme))
                        .moreButtonColor(Color(UIColor.defaultMoreButtonColor(viewConfig: viewConfig, colorScheme: colorScheme)))
                        .expandAnimation(.easeOut(duration: 0.25))
                        .lineSpacing(5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 16)
                }
            }
        }
    }
    
    @ViewBuilder
    private func roomPostContentTextView() -> some View {
        if let room = post.room {
            
            VStack(spacing: 0) {
                let title = post.title.isEmpty ? room.title ?? "" : post.title
                let description = post.text
                
                if !title.isEmpty {
                    
                    if #available(iOS 15, *) {
                        let highlightedTitle = title.highlight(mentions: nil, highlightLink: true, highlightAttributes: [.foregroundColor: viewConfig.theme.primaryColor, .font: UIFont.systemFont(ofSize: AmityTextStyle.bodyBold(.white).getStyle().fontSize, weight: .semibold)])
                        Text(highlightedTitle)
                            .applyTextStyle(.bodyBold(Color(viewConfig.theme.baseColor)))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, description.isEmpty ? 16 : 20)
                        
                    } else {
                        Text(title)
                            .applyTextStyle(.bodyBold(Color(viewConfig.theme.baseColor)))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, description.isEmpty ? 16 : 20)
                    }
                }
                
                if !description.isEmpty {
                    ExpandableText(description, fadeTruncatedText: false)
                        .lineLimit(8)
                        .moreButtonText(AmityLocalizedStringSet.Social.expandableTextSeeMore.localizedString)
                        .font(AmityTextStyle.body(.clear).getFont())
                        .foregroundColor(Color(viewConfig.theme.baseColor))
                        .attributedColor(UIColor.defaultAttributeColor(viewConfig: viewConfig, colorScheme: colorScheme))
                        .moreButtonColor(Color(UIColor.defaultMoreButtonColor(viewConfig: viewConfig, colorScheme: colorScheme)))
                        .expandAnimation(.easeOut(duration: 0.25))
                        .lineSpacing(5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 16)
                }
            }
        }
    }
    
    /// Whether this post's product surface draws at all.
    ///
    /// Nothing on iOS asked: Product off left the tagged run blue and tappable in
    /// the sentence, the "Products tagged" header above the row, and the card and
    /// its price inside it. Android carried half of this and Web the other half;
    /// this is the same question all three now ask.
    private var productTagsVisible: Bool {
        !viewConfig.isHidden(elementId: .productTagListItem)
    }

    @ViewBuilder
    private func postProductCarouselView(_ post: AmityPostModel) -> some View {
        if productTagsVisible, !post.allProductTags.isEmpty {
            AmityProductCarouselView(allProductTags: post.allProductTags, postId: post.postId, pageId: pageId)
                .environmentObject(viewConfig)
                .environmentObject(host)
        }
    }
    
    @ViewBuilder
    private func postEngagementView(_ post: AmityPostModel) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 0) {
                HStack(spacing: 4) {
                    HStack(spacing: -8) {
                        ForEach(Array(post.allReactions.prefix(SocialReactionConfiguration.shared.renderReactionCount).enumerated()), id: \.element) { index, reaction in
                            let reactionType = SocialReactionConfiguration.shared.getReaction(withName: reaction)
                            Circle()
                                .fill(Color(viewConfig.theme.backgroundColor))
                                .frame(width: 22.0, height: 22.0)
                                .overlay(
                                    Image(reactionType.image)
                                        .resizable()
                                        .frame(width: 20.0, height: 20.0)
                                        .clipShape(Circle())
                                )
                                .zIndex(Double(post.allReactions.count - index))
                        }
                    }
                    
                    Text("\(post.reactionsCount.formattedCountString)")
                        .applyTextStyle(.caption(Color(viewConfig.theme.baseColorShade2)))
                    
                    Spacer(minLength: 0)
                }
                .onTapGesture {
                    AmityUserAction.perform {
                        showReactionList.toggle()
                    }
                }
                .isHidden(post.allReactions.count == 0 || viewConfig.isHidden(elementId: .reactionButton))
                
                let commentCountText = post.allCommentCount == 1
                    ? AmityLocalizedStringSet.Social.postCommentCountSingular.localized(arguments: post.allCommentCount.formattedCountString)
                    : AmityLocalizedStringSet.Social.postCommentCountPlural.localized(arguments: post.allCommentCount.formattedCountString)
                Text(commentCountText)
                    .applyTextStyle(.caption(Color(viewConfig.theme.baseColorShade2)))
                    .isHidden(post.allCommentCount == 0 || viewConfig.isHidden(elementId: .commentButton))
                
                Spacer()
                    .isHidden(post.allReactions.count != 0)
            }
            .frame(height: 20)
        }
        .padding([.leading, .trailing], 16)
        .sheet(isPresented: $showReactionList) {
            reactionListSheet
        }
        // Counting only the numbers left the summary band standing when Reaction
        // and Comment were switched off — a row with a height and nothing in it.
        .isHidden(!hasEngagementSummary(post))
    }

    /// Whether anything in the summary row would render.
    private func hasEngagementSummary(_ post: AmityPostModel) -> Bool {
        let showsReactions = post.allReactions.count > 0 && !viewConfig.isHidden(elementId: .reactionButton)
        let showsComments = post.allCommentCount > 0 && !viewConfig.isHidden(elementId: .commentButton)
        return showsReactions || showsComments
    }

    @ViewBuilder
    private func postEngagementActionView(_ post: AmityPostModel) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // The rule belongs to the row under it. With React and Comment gone
            // it was drawing a line above an empty band.
            Rectangle()
                .fill(Color(viewConfig.theme.baseColorShade4))
                .frame(height: 1)
                .isHidden(!hasEngagementSummary(post))
            
            // We do not show "Join community to interact" view anymore
            HStack(spacing: 4) {
                let reactionIcon = AmityIcon.getImageResource(named: viewConfig.getConfig(elementId: .reactionButton, key: "icon", of: String.self) ?? "")
                let reactionTitle = viewConfig.getConfig(elementId: .reactionButton, key: "text", of: String.self) ?? AmityLocalizedStringSet.Comment.reactButtonText.localizedString
                HStack(spacing: 3) {
                    Color.clear
                        .frame(width: 0, height: 0)
                        .captureViewFrameInWindow(onFrame: { rect in
                            viewModel.reactionBarFrame = rect
                        })
                    
                    Image(post.myReaction != nil ? post.myReaction!.image : reactionIcon)
                        .resizable()
                        .frame(width: 20.0, height: 20.0)

                    Text(post.myReaction != nil ? AmityStringProvider.common.resolveReactionDisplayName(post.myReaction!.name) : reactionTitle)
                        .applyTextStyle(.bodyBold(Color(post.myReaction != nil ? viewConfig.theme.baseColor : viewConfig.theme.baseColorShade2)))
                        .lineLimit(1)
                }
                .tapAndDragSimutaneousGesture(longPressSensitivity: 150, tapAction: {
                    ImpactFeedbackGenerator.impactFeedback(style: .light)
                    
                    AmityUserAction.perform(host: host) {
                        let shouldAllowInteraction = self.post.targetCommunity?.isJoined ?? true
                        
                        if !shouldAllowInteraction {
                            Toast.showToast(style: .info, message: AmityLocalizedStringSet.Social.joinCommunityToast.localizedString)
                            return
                        }
                        
                        Task { @MainActor in
                            if let myReaction = post.myReaction {
                                try await viewModel.removeReaction(id: post.postId, name: myReaction.name)
                            } else {
                                try await viewModel.addReaction(id: post.postId)
                            }
                            
                            /// Send didPostReacted event to update global feed data source
                            /// This event is observed in PostFeedViewModel
                            NotificationCenter.default.post(name: .didPostReacted, object: post.object)
                        }
                    }
                }, longPressAction: {
                    ImpactFeedbackGenerator.impactFeedback(style: .heavy)
                    
                    AmityUserAction.perform(host: host) {
                        let shouldAllowInteraction = self.post.targetCommunity?.isJoined ?? true
                        
                        if !shouldAllowInteraction {
                            Toast.showToast(style: .info, message: AmityLocalizedStringSet.Social.joinCommunityToast.localizedString)
                            return
                        }
                        
                        let reactionPickerViewModel = AmitySocialReactionPickerViewModel(referenceType: .post, referenceId: post.postId, currentReaction: post.myReaction?.name)
                        AmitySocialReactionPickerOverlay.shared.show(frame: viewModel.reactionBarFrame, viewModel: reactionPickerViewModel)
                    }
                }, dragChangedAction: { point in
                    AmitySocialReactionPickerOverlay.shared.checkHoveredReactionOnDrag(at: point)
                }, dragEndedAction: { point in
                    AmitySocialReactionPickerOverlay.shared.addHoveredReactionDragEnded(at: point)
                })
                .isHidden(viewConfig.isHidden(elementId: .reactionButton), remove: true)
                .accessibilityIdentifier(AccessibilityID.Social.PostContent.reactionButton)
                
                Button(feedbackStyle: .light, action: {
                    AmityUserAction.perform(host: host) {
                        let shouldAllowInteraction = self.post.targetCommunity?.isJoined ?? true
                        
                        if !shouldAllowInteraction {
                            Toast.showToast(style: .info, message: AmityLocalizedStringSet.Social.joinCommunityToast.localizedString)
                            return
                        }
                        
                        let context = AmityPostContentComponent.Context(category: category, shouldHideTarget: hideTarget, shouldHideMenuButton: hideMenuButton, isCommentTap: true)
                        onTapAction?(context)
                    }
                }) {
                    let commentIcon = AmityIcon.getImageResource(named: viewConfig.getConfig(elementId: .commentButton, key: "icon", of: String.self) ?? "")
                    let commentTitle = viewConfig.getConfig(elementId: .commentButton, key: "text", of: String.self) ?? AmityLocalizedStringSet.Social.postCommentButtonText.localizedString
                    HStack(spacing: 3) {
                        Image(commentIcon)
                            .resizable()
                            .frame(width: 20.0, height: 20.0)
                        
                        Text(commentTitle)
                            .applyTextStyle(.bodyBold(Color(viewConfig.theme.baseColorShade2)))
                    }
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.leading, 8)
                .isHidden(viewConfig.isHidden(elementId: .commentButton), remove: true)
                .accessibilityIdentifier(AccessibilityID.Social.PostContent.commentButton)
                
                Spacer()
                
                shareLinkButton
            }
        }
        .padding(.trailing, 16)
        .padding(.leading, 14)
    }
    
    @ViewBuilder
    private func postInlineCommentView(_ post: AmityPostModel) -> some View {
        // The latest-comment preview under a post in the feed renders a comment,
        // its reactions and a Reply. None of it carried an id of its own.
        if style == .feed, let comment = post.inlineComment,
           !viewConfig.isHidden(elementId: .commentButton) {
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color(viewConfig.theme.baseColorShade4))
                    .frame(height: 1)
                                
                AmityCommentView(
                    comment: comment,
                    hideMeatballButton: true,
                    hideButtonView: false,
                    seeMoreLineLimit: 3
                ) { actionType in
                    handleCommentAction(actionType, post: post)
                }
                .onTapGesture {
                    goToComment(comment.commentId)
                }
                .environmentObject(viewConfig)
                .padding(.top, 10)
                
                if comment.childrenNumber > 0 {
                    Button {
                        goToComment(comment.id, showReplies: true)
                    } label: {
                        HStack {
                            HStack(spacing: 4) {
                                Image(AmityIcon.replyArrowIcon.getImageResource())
                                    .resizable()
                                    .frame(width: 20, height: 20)
                                
                                let repliesCount = comment.childrenNumber
                                let finalText = repliesCount == 1
                                    ? AmityLocalizedStringSet.Social.postViewRepliesSingular.localized(arguments: "\(repliesCount)")
                                    : AmityLocalizedStringSet.Social.postViewRepliesPlural.localized(arguments: "\(repliesCount)")
                                Text(finalText)
                                    .applyTextStyle(.captionBold(Color(viewConfig.theme.secondaryColorShade1)))
                            }
                            .padding(.horizontal, 4)
                            .frame(height: 28, alignment: .leading)
                            
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(.leading, 52)
                    .padding(.top, !(post.targetCommunity?.isJoined ?? true) && comment.reactionsCount == 0 ? 8 : 4)
                }
            }
            .environmentObject(commentCoreViewModel)
        }
    }
    
    private func handleCommentAction(_ actionType: AmityCommentButtonActionType, post: AmityPostModel) {
        switch actionType {
        case .react(_):
            break
        case .reply(let comment, _):
            goToComment(comment.id, showReplyToComment: true)
        case .meatball(_):
            break
        case .userProfile(let userId):
            goToUserProfilePage(userId)
        }
    }
    
    
    func canUserSharePost() -> Bool {
        let canSharePostLink = AmityUIKitManagerInternal.shared.canShareLink(for: .post)
        var isPrivateCommunity = false
        if let community = post.targetCommunity, !community.isPublic {
            isPrivateCommunity = true
        }
        
        return canSharePostLink && !isPrivateCommunity
    }
    
    @ViewBuilder
    var shareLinkButton: some View {
        let canSharePostLink = canUserSharePost()
        
        Button(feedbackStyle: .light, action: {
            showShareBottomSheet = true
        }) {
            let shareIcon = AmityIcon.shareToIcon.imageResource
            HStack(spacing: 3) {
                Image(shareIcon)
                    .resizable()
                    .renderingMode(.template)
                    .foregroundColor(Color(viewConfig.theme.baseColorShade2))
                    .frame(width: 20.0, height: 20.0)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityIdentifier(AccessibilityID.Social.PostContent.shareButton)
        .bottomSheet(isShowing: $showShareBottomSheet, height: .contentSize) {
            VStack(spacing: 0) {
                shareableLinkItemView
            }
            .padding(.bottom, 32)
        }
        .visibleWhen(canSharePostLink)
    }
        
    @ViewBuilder
    var shareableLinkItemView: some View {
        let copyLinkConfig = viewConfig.forElement(.copyLink)
        let shareLinkConfig = viewConfig.forElement(.shareLink)

        BottomSheetItemView(icon: AmityIcon.copyLinkIcon.imageResource, text: copyLinkConfig.text ?? AmityLocalizedStringSet.Social.socialCopyPostLink.localizedString)
            .onTapGesture {
                showShareBottomSheet.toggle()
                
                let shareLink = AmityUIKitManagerInternal.shared.generateShareableLink(for: .post, id: post.postId)
                UIPasteboard.general.string = shareLink
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    Toast.showToast(style: .success, message: AmityLocalizedStringSet.Social.eventInfoLinkCopied.localizedString)
                }
            }
        
        BottomSheetItemView(icon: AmityIcon.shareToIcon.imageResource, text: shareLinkConfig.text ?? AmityLocalizedStringSet.Social.socialShareTo.localizedString)
            .onTapGesture {
                showShareBottomSheet.toggle()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    showShareSheet = true
                }
            }
    }
}

extension AmityPostContentComponent {
    
    @ViewBuilder
    var authorDisplayNameLabel: some View {
        HStack(spacing: 8) {
            Text(post.displayName)
                .applyTextStyle(.bodyBold(Color(viewConfig.theme.baseColor)))
                .lineLimit(1)
                .onTapGesture {
                    self.goToUserProfilePage(post.postedUserId)
                }
            
            if post.isFromBrand {
                Image(AmityIcon.brandBadge.imageResource)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 18, height: 18)
                    .padding(.leading, -4)
                    .opacity(post.isFromBrand ? 1 : 0)
            }
        }
    }
    
    @ViewBuilder
    var communityNameLabel: some View {
        HStack(spacing: 8) {
            if !post.isTargetPublicCommunity {
                Image(AmityIcon.getImageResource(named: "lockBlackIcon"))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
            }
            
            Text(post.targetCommunity?.displayName ?? AmityLocalizedStringSet.General.unknown.localizedString)
                .applyTextStyle(.bodyBold(Color(viewConfig.theme.baseColor)))
                .lineLimit(1)
                .onTapGesture {
                    goToCommunityProfilePage()
                }
            
            if post.isTargetOfficialCommunity {
                let verifiedBadgeIcon = AmityIcon.getImageResource(named: "verifiedBadge")
                Image(verifiedBadgeIcon)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 16, height: 16)
                    .isHidden(viewConfig.isHidden(elementId: .communityOfficialBadge))
            }
        }
    }
    
    @ViewBuilder
    var targetUserNameLabel: some View {
        HStack(spacing: 8) {
            
            Text(post.targetUser?.displayName ?? AmityLocalizedStringSet.General.unknown.localizedString)
                .applyTextStyle(.bodyBold(Color(viewConfig.theme.baseColor)))
                .lineLimit(1)
                .onTapGesture {
                    goToCommunityProfilePage()
                }
        }
    }
    
    @ViewBuilder
    private var reactionListSheet: some View {
        AmityReactionList(post: post.object, pageId: pageId)
            .environmentObject(host)
            .halfSheetPresentation()
    }
    
    private func goToEventDetailPage(_ event: AmityEvent) {
        let eventDetailPage = AmityEventDetailPage(event: event)
        let vc = AmitySwiftUIHostingController(rootView: eventDetailPage)
        host.controller?.navigationController?.pushViewController(vc, animated: true)
    }

    private func goToUserProfilePage(_ userId: String) {
        let context = AmityPostContentComponentBehavior.Context(component: self, userId: userId)
        AmityUIKit4Manager.behaviour.postContentComponentBehavior?.goToUserProfilePage(context: context)
    }
    
    private func goToComment(_ commentId: String, showReplyToComment: Bool = false, showReplies: Bool = false) {
        let page = AmityPostDetailPage(id: post.postId, commentId: commentId, showReplyToComment: showReplyToComment, preloadRepliesOfComment: showReplies, event: context?.event)
        let vc = AmitySwiftUIHostingController(rootView: page)
        host.controller?.navigationController?.pushViewController(vc, animated: true)
    }
    
    private func goToSearchPage(_ keyword: String) {
        let context = AmityPostContentComponentBehavior.Context(component: self, searchKeyword: keyword)
        AmityUIKit4Manager.behaviour.postContentComponentBehavior?.goToSocialGlobalSearchPage(context: context)
    }

    private func openProductWebView(productId: String) {
        guard let productTag = post.textProductTags?.first(where: { $0.productId == productId }) else { return }
        let context = AmityGlobalBehavior.Context(host: nil, product: productTag.object)
        AmityUIKit4Manager.behaviour.globalBehavior?.onPostProductTagClick(context: context)
    }

    private func goToCommunityProfilePage() {
        let context = AmityPostContentComponentBehavior.Context(component: self)
        AmityUIKit4Manager.behaviour.postContentComponentBehavior?.goToCommunityProfilePage(context: context)
    }
}

struct PostAuthorBadge: View {
    
    @EnvironmentObject private var viewConfig: AmityViewConfigController
    
    enum BadgeType {
        case moderator
        case host
    }
    
    let badgeType: BadgeType
    let icon: ImageResource
    let title: String
    
    var body: some View {
        switch badgeType {
        case .moderator:
            // Shared moderator pill — single source of truth for the shield tint.
            AmityModeratorLabelBadge(viewConfig: viewConfig, icon: icon, title: title)
        case .host:
            HStack(spacing: 3) {
                Image(icon)
                    .resizable()
                    .frame(width: 12, height: 12)
                    .padding(.leading, 6)
                Text(title)
                    .applyTextStyle(.captionSmall(Color(AmityFixedColor.shared.eventHost)))
                    .padding(.trailing, 6)
            }
            .frame(height: 20)
            .background(Color(AmityFixedColor.shared.eventHostBg))
            .clipShape(RoundedCorner(radius: 10))
        }
    }
}


class AmityPostContentComponentViewModel: ObservableObject {
    private let reactionManager = ReactionManager()
    private let permissionChecker = CommunityPermissionChecker()
    
    @Published var hasDeletePermission: Bool = false
    /// REVIEW_COMMUNITY_POST — a reviewer's edit bypasses the admin re-approval flow.
    @Published var canReviewPost: Bool = false

    var reactionBarFrame: CGRect = .zero

    init() {}

    func checkPermissions(post: AmityPostModel) {
        if post.isOwner {
            hasDeletePermission = true
        }

        let communityId = post.targetCommunity?.communityId
        Task { @MainActor in
            if !post.isOwner {
                hasDeletePermission = await PostPermissionChecker.hasDeletePostPermission(communityId: communityId)
            }
            guard let communityId else { return }
            canReviewPost = await CommunityPermissionChecker.hasReviewCommunityPostPermission(communityId: communityId)
        }
    }
    
    func addReaction(id: String) async throws {
        try await reactionManager.addReaction(.like, referenceId: id, referenceType: .post)
    }
    
    func removeReaction(id: String, name: String) async throws {
        try await reactionManager.removeReaction(name, referenceId: id, referenceType: .post)
    }
}

extension AmityPostContentComponent {
    
    // Context used to render the post
    public class Context {
        var showPollResults: Bool
        var category: AmityPostCategory
        var hidePostTarget: Bool
        var hideMenuButton: Bool
        var isClipPost: Bool
        var searchKeyword: String
        var event: AmityEvent?
        var isEventPost: Bool
        /// True when the tap came from the Comment button, not from the post body.
        var isCommentTap: Bool


        public init(shouldShowPollResults: Bool = false,
                    category: AmityPostCategory = .general,
                    shouldHideTarget: Bool = false,
                    shouldHideMenuButton: Bool = false,
                    isClipPost: Bool = false,
                    searchKeyword: String = "",
                    event: AmityEvent? = nil,
                    isCommentTap: Bool = false
        ) {
            self.showPollResults = shouldShowPollResults
            self.category = category
            self.hidePostTarget = shouldHideTarget
            self.hideMenuButton = shouldHideMenuButton
            self.isClipPost = isClipPost
            self.searchKeyword = searchKeyword
            self.event = event
            self.isEventPost = event != nil
            self.isCommentTap = isCommentTap
        }
    }
}
