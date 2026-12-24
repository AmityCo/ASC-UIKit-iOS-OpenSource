//
//  AmityPostDetailPage.swift
//  AmityUIKit4
//
//  Created by Zay Yar Htun on 5/10/24.
//

import SwiftUI
import AmitySDK
import Combine

public struct AmityPostDetailPage: AmityPageView {
    @EnvironmentObject public var host: AmitySwiftUIHostWrapper
    @StateObject private var viewModel: AmityPostDetailPageViewModel
    
    @StateObject private var commentCoreViewModel: CommentCoreViewModel
    @StateObject private var commentComposerViewModel: CommentComposerViewModel
    @StateObject private var commentBottomSheetViewModel: CommentBottomSheetViewModel
    @StateObject private var viewConfig: AmityViewConfigController
    @StateObject private var networkMonitor = NetworkMonitor()
    @State private var showBottomSheet: Bool = false
    @State private var showShareSheet: Bool = false
    
    private var context: AmityPostContentComponent.Context?
    private var commentId: String?
    private var showReplyToComment: Bool = false
    
    public var id: PageId {
        .postDetailPage
    }
    
    public init(id: String, commentId: String? = nil, parentId: String? = nil, rootCommentId: String? = nil, showReplyToComment: Bool = false, preloadRepliesOfComment: Bool = false, event: AmityEvent? = nil) {
        let postDetailViewModel = AmityPostDetailPageViewModel(id: id)
        self.commentId = commentId
        self.showReplyToComment = showReplyToComment
        self.context = AmityPostContentComponent.Context(event: event)
        self._viewModel = StateObject(wrappedValue: postDetailViewModel)
        self._commentCoreViewModel = StateObject(wrappedValue: CommentCoreViewModel(referenceId: id, referenceType: .post, hideEmptyText: true, hideCommentButtons: false, communityId: postDetailViewModel.post?.targetCommunity?.communityId, targetCommentId: commentId, targetCommentParentId: parentId, rootCommentId: rootCommentId, preloadRepliesOfComment: preloadRepliesOfComment, event: event))
        self._commentComposerViewModel = StateObject(wrappedValue: CommentComposerViewModel(referenceId: id, referenceType: .post, community: postDetailViewModel.post?.targetCommunity, allowCreateComment: true))
        self._viewConfig = StateObject(wrappedValue: AmityViewConfigController(pageId: .postDetailPage))
        self._commentBottomSheetViewModel = StateObject(wrappedValue: CommentBottomSheetViewModel())
    }
    
    // Post with context
    public init(post: AmityPost, context: AmityPostContentComponent.Context?) {
        self.context = context
        self._viewModel = StateObject(wrappedValue: AmityPostDetailPageViewModel(post: post))
        self._commentCoreViewModel = StateObject(wrappedValue: CommentCoreViewModel(referenceId: post.postId, referenceType: .post, hideEmptyText: true, hideCommentButtons: false, communityId: post.targetCommunity?.communityId, event: context?.event))
        self._commentComposerViewModel = StateObject(wrappedValue: CommentComposerViewModel(referenceId: post.postId, referenceType: .post, community: post.targetCommunity, allowCreateComment: true))
        self._viewConfig = StateObject(wrappedValue: AmityViewConfigController(pageId: .postDetailPage))
        self._commentBottomSheetViewModel = StateObject(wrappedValue: CommentBottomSheetViewModel())
    }
    
    public var body: some View {
        ZStack {
            
            PostDetailEmptyStateView()
                .opacity(viewModel.isPostDeleted ? 1 : 0)
            
            VStack(spacing: 0) {
                navigationBarView
                    // The post scrolls below the navigation bar.
                    .limitsFeedAutoPlayViewport(.bottom)
                
                Rectangle()
                    .fill(Color(viewConfig.theme.baseColorShade4))
                    .frame(height: 1)
                    .isHidden(!commentCoreViewModel.hasScrolledToTop)
                
                if viewModel.isLoading {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 8) {
                            RoundedRectangle(cornerRadius: 32)
                                .fill(Color(viewConfig.theme.baseColorShade4))
                                .frame(width: 32, height: 32)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                SkeletonRectangle(height: 8, width: 180)
                                SkeletonRectangle(height: 8, width: 64)
                            }
                            
                            Spacer()
                        }
                        .padding(.vertical, 12)
                        
                        SkeletonRectangle(height: 8, width: 240)
                        SkeletonRectangle(height: 8, width: 180)
                        SkeletonRectangle(height: 8, width: 290)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                } else {
                    VStack(spacing: 0) {
                        CommentCoreView(headerView: {
                            VStack(spacing: 4) {
                                if let postModel = viewModel.post {
                                    AmityPostContentComponent(post: postModel.object, style: .detail, context: getPostComponentContext(), onTapAction: { tapContext in

                                        if postModel.dataTypeInternal == .clip, tapContext?.isClipPost == true {
                                            if let media = postModel.medias.first, let mediaURL = URL(string: media.clip?.fileURL ?? "") {
                                                let clipPost = ClipPost(id: postModel.postId, url: mediaURL, model: postModel)
                                                let provider = SingleClipService(clipPost: clipPost)
                                                let feedView = AmityClipFeedPage(provider: provider)
                                                let hostingView = AmitySwiftUIHostingController(rootView: feedView)
                                                
                                                self.host.controller?.navigationController?.pushViewController(hostingView, animated: true)
                                            }
                                        } else if tapContext?.isCommentTap == true {
                                            commentComposerViewModel.requestFocus()
                                        }
                                    }, pageId: id)
                                    // The post's video plays here by the feed's rules, from where the feed left it.
                                    .hostsFeedAutoPlay()
                                    Rectangle()
                                        .fill(Color(viewConfig.theme.baseColorShade4))
                                        .frame(height: 1)
                                } else {
                                    PostContentSkeletonView()
                                }
                            }
                        },viewModel: commentCoreViewModel, commentButtonAction: self.commentButtonAction(_:))
                        .bottomSheet(isShowing: $commentBottomSheetViewModel.sheetState.isShown,
                                     height: (commentBottomSheetViewModel.sheetState.comment?.isOwner ?? false || commentBottomSheetViewModel.hasDeletePermission) ? .fixed(204) : .fixed(148),
                                     backgroundColor: Color(viewConfig.theme.backgroundColor)) {
                            CommentBottomSheetView(viewModel: commentBottomSheetViewModel, bottomBarHeight: Toast.bottomBarHeight) { comment in
                                commentCoreViewModel.editingComment = comment
                            } reportAction: { comment in
                                let commentId = comment?.commentId ?? ""

                                // Dismiss bottom sheet
                                host.controller?.dismiss(animated: false)

                                let membershipStatus = PostTargetMembershipStatus.determineStatus(isJoined: viewModel.post?.targetCommunity?.isJoined)
                                if membershipStatus == .nonMember {
                                    AmityUIKit4Manager.behaviour.globalBehavior?.handleNonMemberAction(context: .init(host: host))
                                    return
                                }

                                AmityUserAction.perform(host: host) {
                                    let page = AmityContentReportPage(type: .comment(id: commentId, isReply: comment?.parentId != nil), bottomBarHeight: Toast.bottomBarHeight)
                                        .updateTheme(with: viewConfig)
                                    let vc = AmitySwiftUIHostingNavigationController(rootView: page)
                                    vc.isNavigationBarHidden = true
                                    // Wait for the bottom-sheet dismissal animation (0.35s) to finish
                                    // before presenting, otherwise UIKit silently drops the present.
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                        self.host.controller?.present(vc, animated: true)
                                    }
                                }
                            }
                        }
                        
                        let isComposerHidden = !(viewModel.post?.targetCommunity?.isJoined ?? true) || AmityUIKitManagerInternal.shared.isGuestUser
                        CommentComposerView(viewModel: commentComposerViewModel, onL2ReplyCreated: { comment, l1ParentId in
                                commentCoreViewModel.registerOptimisticL2Reply(comment: comment, l1ParentId: l1ParentId)
                            }, onReplyCreated: { replyTargetCommentId in
                                commentCoreViewModel.expandRepliesForCommentId = replyTargetCommentId
                            })
                            .isHidden(isComposerHidden)
                    }
                    .opacity(viewModel.isPostDeleted ? 0 : 1)
                }
            }
        }
        .sheet(isPresented: $commentCoreViewModel.adSeetState.isShown, content: {
            if let ad = commentCoreViewModel.adSeetState.ad {
                AmityAdInfoView(advertiserName: ad.advertiser?.companyName ?? "-")
            }
        })
        .sheet(isPresented: $showShareSheet) {
            if let postId = viewModel.post?.postId {
                let shareLink = AmityUIKitManagerInternal.shared.generateShareableLink(for: .post, id: postId)
                ShareActivitySheetView(link: shareLink)
            }
        }
        .background(Color(viewConfig.theme.backgroundColor).ignoresSafeArea())
        .updateTheme(with: viewConfig)
        .feedAutoPlayViewport()
        // The page's menu, comment and share sheets cover the post, so its video stops underneath.
        .suspendsFeedAutoPlay(showBottomSheet || showShareSheet || commentBottomSheetViewModel.sheetState.isShown)
        .onChange(of: networkMonitor.isConnected) { isConnected in
            if !isConnected {
                Toast.showToast(style: .warning, message: AmityLocalizedStringSet.Social.noInternetConnection.localizedString)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                if showReplyToComment,
                    let item = commentCoreViewModel.targetComment,
                    case .content(let comment) = item.type {
                    // comment is always L0 in this path; resolved parent is its own commentId
                    commentComposerViewModel.replyState = (true, comment, comment.commentId)
                }
            }
            
            host.controller?.navigationController?.isNavigationBarHidden = true
        }
    }
    
    private var navigationBarView: some View {
        return AmityNavigationBar(title: AmityLocalizedStringSet.Social.postDetailPageTitle.localizedString, showBackButton: true) {
            
            if let postModel = viewModel.post {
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
                .isHidden(viewConfig.isHidden(elementId: .menuButton))
                .bottomSheet(isShowing: $showBottomSheet, height: .contentSize, backgroundColor: Color(viewConfig.theme.backgroundColor)) {
                    
                    PostBottomSheetView(isShown: $showBottomSheet, post: postModel, toastBottomPadding: Toast.bottomBarPadding) { postAction in
                        
                        switch postAction {
                        case .editPost:
                            showBottomSheet.toggle()
                            
                            // Dismiss bottomsheet
                            host.controller?.dismiss(animated: false)
                            
                            let editOption = AmityPostComposerOptions.editOptions(mode: postModel.dataTypeInternal == .clip ? .editClip : .edit, post: postModel)
                            let view = AmityPostComposerPage(options: editOption)
                            let controller = AmitySwiftUIHostingController(rootView: view)
                            
                            let navigationController = UINavigationController(rootViewController: controller)
                            navigationController.modalPresentationStyle = .fullScreen
                            navigationController.navigationBar.isHidden = true
                            host.controller?.present(navigationController, animated: true)
                        case .deletePost:
                            host.controller?.navigationController?.popViewController(animated: true)
                        case .closePoll:
                            break
                        case .reportPost:
                            // Dismiss toggle
                            showBottomSheet.toggle()

                            if let community = viewModel.post?.targetCommunity, !community.isJoined {
                                Toast.showToast(style: .info, message: AmityLocalizedStringSet.Social.joinCommunityToast.localizedString)
                                return
                            }
                            
                            AmityUserAction.perform {
                                // Dismiss bottom sheet
                                host.controller?.dismiss(animated: false)
                                
                                let postId = postModel.postId
                                
                                let page = AmityContentReportPage(type: .post(id: postId), bottomBarHeight: Toast.bottomBarHeight)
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
            } else {
                Rectangle()
                    .fill(.clear)
                    .frame(width: 24, height: 24)
            }
        }
    }
    
    func commentButtonAction(_ type: AmityCommentButtonActionType) {
        switch type {
        case .react(_): break
            // Do nothing since it has rendering orchestration issue.
        case .reply(let comment, let resolvedParentId):
            commentComposerViewModel.handleReplyAction(comment: comment, resolvedParentId: resolvedParentId)
        case .meatball(let comment):
            hideKeyboard()
            
            commentBottomSheetViewModel.hasDeletePermission = viewModel.hasDeleteCommentPermission
            commentBottomSheetViewModel.sheetState.isShown.toggle()
            commentBottomSheetViewModel.sheetState.comment = comment
        case .userProfile(let userId):
            let context = AmityPostDetailPageBehavior.Context(page: self, userId: userId)
            AmityUIKitManagerInternal.shared.behavior.postDetailPageBehavior?.goToUserProfilePage(context: context)
        }
    }
    
    func getPostComponentContext() -> AmityPostContentComponent.Context {
        let componentContext = context ?? AmityPostContentComponent.Context(category: context?.category ?? .general, shouldHideTarget: context?.hidePostTarget ?? false)
        componentContext.hideMenuButton = true
        return componentContext
    }
}
