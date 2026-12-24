//
//  CommentComposerView.swift
//  AmityUIKit4
//
//  Created by Zay Yar Htun on 5/17/24.
//

import SwiftUI
import AmitySDK

struct CommentComposerView: View {
    @EnvironmentObject private var viewConfig: AmityViewConfigController
    
    private let avatarURL: URL? = AmityUIKitManagerInternal.shared.client.user?.snapshot?.resolvedAvatarURL
    private let displayName: String = AmityUIKitManagerInternal.shared.client.user?.snapshot?.displayName ?? ""
    @ObservedObject private var viewModel: CommentComposerViewModel
    private let onL2ReplyCreated: ((_ comment: AmityComment, _ l1ParentId: String) -> Void)?
    private let onReplyCreated: ((_ replyTargetCommentId: String) -> Void)?
    
    init(viewModel: CommentComposerViewModel,
         onL2ReplyCreated: ((_ comment: AmityComment, _ l1ParentId: String) -> Void)? = nil,
         onReplyCreated: ((_ replyTargetCommentId: String) -> Void)? = nil) {
        self.viewModel = viewModel
        self.onL2ReplyCreated = onL2ReplyCreated
        self.onReplyCreated = onReplyCreated
    }
    
    /// §10.2: the composer bar is Comment's wherever it mounts — post detail,
    /// and the comment tray that stories and the clip feed open. It carried no
    /// id and never asked, so switching Comment off took the count and the
    /// list away and left the composer standing (PDT-5563).
    static func isShown(on pageId: PageId?) -> Bool {
        !AmityUIKitConfigController.shared.isExcluded(
            configId: "\(pageId?.rawValue ?? "*")/\(ComponentId.commentComposerBar.rawValue)/*")
    }

    var body: some View {
        if Self.isShown(on: viewConfig.pageId) {
            contentView
                .keyboardTapOutsideSkip()
        }
    }
    
    @ViewBuilder
    var contentView: some View {
        if viewModel.allowCreateComment {
            HStack(spacing: 0) {
                Text(AmityLocalizedStringSet.Story.replyingTo.localizedString)
                    .applyTextStyle(.body(Color(viewConfig.theme.baseColor)))
                    .padding(.leading, 16)
                Text(" \(viewModel.replyState.comment?.displayName ?? AmityLocalizedStringSet.General.anonymous)")
                    .applyTextStyle(.bodyBold(Color(viewConfig.theme.baseColor)))
                    .lineLimit(1)
                Spacer()
                Button {
                    viewModel.replyState = (false, nil, nil)
                } label: {
                    Image(AmityIcon.grayCloseIcon.getImageResource())
                        .frame(width: 20, height: 20)
                        .padding(.trailing, 16)
                }
            }
            .frame(height: 40)
            .background(Color(viewConfig.theme.baseColorShade4))
            .isHidden(!viewModel.replyState.showToReply)
            
            Rectangle()
                .fill(Color(viewConfig.theme.baseColorShade4))
                .frame(height: 1)
            
            HStack(spacing: 8) {
                AmityUserProfileImageView(displayName: displayName, avatarURL: avatarURL)
                    .frame(width: 32, height: 32)
                    .clipShape(.circle)
                    .padding(.leading, 12)
                    .accessibilityIdentifier(AccessibilityID.AmityCommentTrayComponent.CommentComposer.avatarImageView)
                
                AmityTextEditorView(.comment(communityId: viewModel.community?.communityId ?? ""), text: $viewModel.text, mentionData: $viewModel.mentionData, textViewHeight: 34.0)
                    .placeholder(AmityLocalizedStringSet.Comment.commentTextFieldPlacholder.localizedString)
                    .maxExpandableHeight(120.0)
                    .autoFocus(viewModel.replyState.showToReply || viewModel.focusRequested)
                    .textColor(viewConfig.theme.baseColor)
                    .backgroundColor(viewConfig.theme.backgroundColor)
                    .hightlightColor(viewConfig.theme.primaryColor)
                    .padding([.leading, .trailing], 12)
                    .padding([.top, .bottom], 5)
                    .background(RoundedRectangle(cornerRadius: 30)
                        .fill(Color(viewConfig.theme.baseColorShade4))
                    )
                    .accessibilityIdentifier(AccessibilityID.AmityCommentTrayComponent.CommentComposer.textField)
                    .id(viewModel.prefillVersion)
                
                Button {
                    Task {
                        do {
                            let isL2Reply = viewModel.replyState.resolvedParentId != nil
                            let parentId = viewModel.replyState.showToReply ? (viewModel.replyState.resolvedParentId ?? viewModel.replyState.comment?.commentId) : nil
                            let replyTargetCommentId = viewModel.replyState.comment?.commentId
                            let newComment = try await viewModel.createComment(text: viewModel.text, parentId: parentId, mentionData: viewModel.mentionData)
                            if isL2Reply, let l1ParentId = parentId {
                                onL2ReplyCreated?(newComment, l1ParentId)
                            }
                            if let targetId = replyTargetCommentId {
                                onReplyCreated?(targetId)
                            }
                        } catch {
                            let message: String
                            if error.isAmityErrorCode(.banWordFound) {
                                message = AmityLocalizedStringSet.Comment.commentWithBannedWordsErrorMessage.localizedString
                            } else if error.isAmityErrorCode(.linkNotAllowed) {
                                message = AmityLocalizedStringSet.Comment.commentWithNotAllowedLink.localizedString
                            } else if error.isAmityErrorCode(.itemNotFound) {
                                if viewModel.replyState.showToReply {
                                    if viewModel.replyState.comment?.isParent == true {
                                        message = AmityLocalizedStringSet.Comment.commentUnavailableToastMessage.localizedString
                                    } else {
                                        message = AmityLocalizedStringSet.Comment.replyUnavailableToastMessage.localizedString
                                    }
                                } else if let post = viewModel.post, post.dataTypeInternal == .clip {
                                    message = AmityLocalizedStringSet.Comment.clipNoLongerAvailable.localizedString
                                } else {
                                    message = AmityLocalizedStringSet.Comment.postUnavailableToastMessage.localizedString
                                }
                            } else {
                                message = error.localizedDescription
                            }
                            
                            Toast.showToast(style: .warning, message: message)
                        }
                        viewModel.replyState = (false, nil, nil)
                        viewModel.focusRequested = false
                        viewModel.text.removeAll()
                    }
                    
                    hideKeyboard()
                } label: {
                    Text(AmityLocalizedStringSet.General.post.localizedString)
                        .foregroundColor(Color(viewConfig.theme.primaryColor.withAlphaComponent(viewModel.text.isEmpty ? 0.3 : 1.0)))
                }
                .buttonStyle(.plain)
                .padding(.trailing, 12)
                .disabled(viewModel.text.isEmpty)
                .accessibilityIdentifier(AccessibilityID.AmityCommentTrayComponent.CommentComposer.postButton)
            }
            .padding([.bottom, .top], 10)
        } else {
            HStack(spacing: 16) {
                Image(AmityIcon.lockIcon.getImageResource())
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 20, height: 20)
                    .padding(.leading, 16)
                    .foregroundColor(Color(viewConfig.theme.baseColor))
                
                Text(AmityLocalizedStringSet.Comment.disableCreateCommentText.localizedString)
                    .applyTextStyle(.body(Color(viewConfig.theme.baseColor)))
                    .accessibilityIdentifier(AccessibilityID.AmityCommentTrayComponent.CommentComposer.disableTextView)
                Spacer()
            }
            .frame(height: 20)
            .padding([.bottom, .top], 10)
        }
    }
}


class CommentComposerViewModel: ObservableObject {
    
    let referenceId: String
    let referenceType: AmityCommentReferenceType
    let community: AmityCommunity?
    @Published var allowCreateComment: Bool
    
    @Published var replyState: (showToReply: Bool, comment: AmityCommentModel?, resolvedParentId: String?) = (false, nil, nil)
    @Published var text: String = ""
    @Published var mentionData: MentionData = MentionData()
    @Published var prefillVersion: Int = 0
    @Published var focusRequested: Bool = false

    private let commentManager = CommentManager()
    private let postManager = PostManager()
    
    var post: AmityPostModel?
    
    init(referenceId: String, referenceType: AmityCommentReferenceType, community: AmityCommunity?, allowCreateComment: Bool) {
        self.referenceId = referenceId
        self.referenceType = referenceType
        self.community = community
        self.allowCreateComment = allowCreateComment
        if referenceType == .post {
            if let localPost = postManager.getPost(withId: referenceId).snapshot {
                self.post = AmityPostModel(post: localPost)
            }
        }
    }
    
    @MainActor
    @discardableResult
    func createComment(text: String, parentId: String? = nil, mentionData: MentionData?) async throws -> AmityComment {
        let links = AmityPreviewLinkWizard.shared.buildLinks(from: text)
        let createOptions = AmityCommentCreateOptions(referenceId: referenceId, referenceType: referenceType, text: text, parentId: parentId, metadata: mentionData?.metadata, mentioneeBuilder: mentionData?.mentionee, links: links.isEmpty ? nil : links)

        // Read before the SDK call: the SDK adds 1 to the story before createComment returns.
        let countStore = AmityStoryCommentCountStore.shared
        let storyCountBaseline = referenceType == .story ? countStore.baseline(for: referenceId) : nil

        let comment = try await commentManager.createComment(createOptions: createOptions)

        // A comment held for review is not public yet, so it does not count.
        if let storyCountBaseline, comment.approvalStatus != .pending {
            countStore.onCommentCountChanged(storyId: referenceId, baseline: storyCountBaseline, delta: 1)
        }
        return comment
    }

    func applyMentionPrefill(for comment: AmityCommentModel) {
        let displayName = comment.displayName
        let mention = AmityMention(type: .user, index: 0, length: displayName.count, userId: comment.userId)
        let metadata = AmityMetadataMapper.metadata(mentions: [mention], hashtags: [])

        let mentioneeBuilder = AmityMentioneesBuilder()
        mentioneeBuilder.mentionUsers(userIds: [comment.userId])

        let prefillData = MentionData()
        prefillData.metadata = metadata
        prefillData.mentionee = mentioneeBuilder

        self.text = "@\(displayName) "
        self.mentionData = prefillData
        self.prefillVersion += 1
    }
    
    /// The text editor focuses itself only once, when it first appears, so bumping
    /// prefillVersion rebuilds it (the same way Reply does) to let it focus again.
    func requestFocus() {
        focusRequested = true
        prefillVersion += 1
    }

    func handleReplyAction(comment: AmityCommentModel, resolvedParentId: String?) {
        replyState = (true, comment, resolvedParentId ?? comment.commentId)
        let isL2Comment = comment.parentId != nil
        let isOwnComment = comment.userId == AmityUIKitManagerInternal.shared.currentUserId
        if isL2Comment && !isOwnComment {
            applyMentionPrefill(for: comment)
        } else {
            prefillVersion += 1
        }
    }
}

