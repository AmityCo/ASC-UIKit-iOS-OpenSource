//
//  AmityCommentTrayComponent.swift
//  AmityUIKit4
//
//  Created by Zay Yar Htun on 1/29/24.
//

import SwiftUI
import AmitySDK

public struct AmityCommentTrayComponent: AmityComponentView {
    @EnvironmentObject public var host: AmitySwiftUIHostWrapper
    
    public var pageId: PageId?
    
    public var id: ComponentId {
        .commentTrayComponent
    }
    
    @StateObject private var commentCoreViewModel: CommentCoreViewModel
    @StateObject private var commentComposerViewModel: CommentComposerViewModel
    @StateObject private var commentBottomSheetViewModel: CommentBottomSheetViewModel
    
    private let avatarURL: URL? = AmityUIKitManagerInternal.shared.client.user?.snapshot?.resolvedAvatarURL
    @StateObject private var viewConfig: AmityViewConfigController
    @Environment(\.colorScheme) private var colorScheme
    
    public init(referenceId: String, 
                referenceType: AmityCommentReferenceType,
                community: AmityCommunity? = nil,
                shouldAllowInteraction: Bool = false,
                shouldAllowCreation: Bool = false,
                pageId: PageId? = nil) {
        
        self._commentCoreViewModel = StateObject(wrappedValue: CommentCoreViewModel(referenceId: referenceId, referenceType: referenceType, hideEmptyText: false, hideCommentButtons: !shouldAllowInteraction, communityId: community?.communityId))
        self._commentComposerViewModel = StateObject(wrappedValue: CommentComposerViewModel(referenceId: referenceId, referenceType: referenceType, community: community, allowCreateComment: shouldAllowCreation))
        self._viewConfig = StateObject(wrappedValue: AmityViewConfigController(pageId: pageId, componentId: .commentTrayComponent))
        self.pageId = pageId
        
        let bottomSheetVM = CommentBottomSheetViewModel()
        bottomSheetVM.storyIdForCount = referenceType == .story ? referenceId : nil
        bottomSheetVM.checkDeletePermission(communityId: community?.communityId)
        self._commentBottomSheetViewModel = StateObject(wrappedValue: bottomSheetVM)
    }
    
    public var body: some View {
        VStack(alignment: .center, spacing: 0) {
            BottomSheetDragIndicator()
                .foregroundColor(Color(viewConfig.defaultLightTheme.baseColorShade3))
            
            Text(AmityLocalizedStringSet.Comment.commentTrayComponentTitle.localizedString)
                .applyTextStyle(.titleBold(Color(viewConfig.theme.baseColor)))
                .padding(.bottom, 17)
                .accessibilityIdentifier(AccessibilityID.AmityCommentTrayComponent.titleTextView)
            
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(viewConfig.theme.baseColorShade4))
            
            CommentCoreView(viewModel: commentCoreViewModel, commentButtonAction: self.commentButtonAction(_:))
            
            // The divider belongs to the composer: without it, a line is left
            // under the list where the composer was.
            if !AmityUIKitManagerInternal.shared.isGuestUser && CommentComposerView.isShown(on: pageId) {
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color(viewConfig.theme.baseColorShade4))
        
                CommentComposerView(viewModel: commentComposerViewModel, onL2ReplyCreated: { comment, l1ParentId in
                        commentCoreViewModel.registerOptimisticL2Reply(comment: comment, l1ParentId: l1ParentId)
                    }, onReplyCreated: { replyTargetCommentId in
                        commentCoreViewModel.expandRepliesForCommentId = replyTargetCommentId
                    })
                    .isHidden(commentCoreViewModel.hideCommentButtons, remove: true)
            }
        }
        .bottomSheet(isShowing: $commentBottomSheetViewModel.sheetState.isShown,
                     height: (commentBottomSheetViewModel.sheetState.comment?.isOwner ?? false || commentBottomSheetViewModel.hasDeletePermission) ? .fixed(204) : .fixed(148),
                     backgroundColor: Color(viewConfig.theme.backgroundColor)) {
            CommentBottomSheetView(viewModel: commentBottomSheetViewModel, bottomBarHeight: Toast.bottomBarHeight) { comment in
                commentCoreViewModel.editingComment = comment
            } reportAction: { comment in

                let commentId = comment?.commentId ?? ""

                if commentCoreViewModel.targetMembershipStatus == .nonMember {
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
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        UIApplication.topViewController()?.present(vc, animated: true)
                    }
                }
            }
        }
        .background(Color(viewConfig.theme.backgroundColor).ignoresSafeArea())
        .updateTheme(with: viewConfig)
    }
    
    func commentButtonAction(_ type: AmityCommentButtonActionType) {
        switch type {
        case .react(_): break
            // Do nothing since it has rendering orchestration issue.
        case .reply(let comment, let resolvedParentId):
            commentComposerViewModel.handleReplyAction(comment: comment, resolvedParentId: resolvedParentId)
        case .meatball(let comment):
            hideKeyboard() 
            
            commentBottomSheetViewModel.sheetState.isShown.toggle()
            commentBottomSheetViewModel.sheetState.comment = comment
        case .userProfile(let userId):
            
            // Preserving existing behavior. Investigate why its needed
            if let presentedController = host.controller?.presentedViewController {
                presentedController.dismiss(animated: false)
                
                let context = AmityCommentTrayComponentBehavior.Context(component: self, userId: userId)
                AmityUIKitManagerInternal.shared.behavior.commentTrayComponentBehavior?.goToUserProfilePage(context: context)
            } else {
                host.controller?.dismiss(animated: true) {
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        let topController = UIApplication.topViewController()
                                                
                        let page = AmityUserProfilePage(userId: userId)
                        let vc = AmitySwiftUIHostingController(rootView: page)
                        topController?.navigationController?.pushViewController(vc, animated: true)

                    }
                }
            }
        }
    }
}
