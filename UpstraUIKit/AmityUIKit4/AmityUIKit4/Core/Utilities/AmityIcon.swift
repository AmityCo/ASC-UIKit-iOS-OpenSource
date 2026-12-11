//
//  AmityIcon.swift
//  AmityUIKit4
//
//  Created by Zay Yar Htun on 11/27/23.
//

import UIKit

enum AmityIcon: String, ImageResourceProvider {
    // MARK: Story
    case verifiedBadge = "verifiedBadge"
    case verifiedBadgeWithBorder = "verifiedBadgeWithBorder"
    case createStoryIcon = "createStoryIcon"
    case errorStoryIcon = "errorStoryIcon"
    case closeIcon = "closeIcon"
    case grayCloseIcon = "grayCloseIcon"
    case threeDotIcon = "threeDotIcon"
    case statusSuccessIcon = "statusSuccessIcon"
    case statusWarningIcon = "statusWarningIcon"
    case statusLoadingIcon = "statusLoadingIcon"
    case statusInfoIcon = "statusInfoIcon"
    case defaultCommunityAvatar = "defaultCommunityAvatar"
    case flagIcon = "flagIcon"
    case unflagIcon = "unflagIcon"
    case lockIcon = "lockIcon"
    case lockBlackIcon = "lockBlackIcon"
    case settingIcon = "settingIcon"
    
    // AmityCreateStoryPage Icons
    case backgroundedCloseIcon = "backgroundedCloseIcon"
    case galleryIcon = "galleryIcon"
    case flipCameraIcon = "flipCameraIcon"
    case flashOffIcon = "flashOffIcon"
    case flashOnIcon = "flashOnIcon"
    case cameraShutterIcon = "cameraShutterIcon"
    case videoShutterIcon = "videoShutterIcon"
    case videoShutterRecordingIcon = "videoShutterRecordingIcon"
    
    // AmityDraftStoryPage Icons
    case backArrowIcon = "backArrowIcon"
    case nextIcon = "nextIcon"
    case aspectRatioIcon = "aspectRatioIcon"
    case hyperLinkIcon = "hyperLinkIcon"
    case hyperLinkBlueIcon = "hyperLinkBlueIcon"
    case trashBinRedIcon = "trashBinRedIcon"
    // Ringed variant reads correctly on dark surfaces; the plain one is used in light mode.
    case likeReactionIcon = "socialReactionLike"
    case likeReactionPlainIcon = "likeReactionIcon"
    
    // AmityViewStoryPage Icons
    case verifiedWhiteBadge = "verifiedWhiteBadge"
    case eyeIcon = "eyeIcon"
    case storyLikeIcon = "storyLikeIcon"
    case storyCommentIcon = "storyCommentIcon"
    case avatarPlaceholder = "avatarPlaceholder"
    case defaultCommunity = "defaultCommunity"
    case muteIcon = "muteIcon"
    case unmuteIcon = "unmuteIcon"
    case trashBinIcon = "trashBinIcon"
    
    
    // AmityCommentTrayComponent Icons
    case meetballIcon = "meetballIcon"
    case replyArrowIcon = "replyArrowIcon"
    case deletedMessageIcon = "deletedMessageIcon"
    case editCommentIcon = "editCommentIcon"
    case editPostEvent = "editPostEvent"
    case moderatorBadgeIcon = "moderatorBadgeIcon"
    case commentFailedIcon = "failedCommentIcon"
    
    // AmityTargetSelectionPage Icons
    case backIcon = "backIcon"
    // AmityMessageListBubble Icons
    case trashBinWhiteIcon = "trashBinWhiteIcon"
    
    case emptyReaction = "emptyReactionIcon"
    
    // MARK: Chat
    enum Chat: String, ImageResourceProvider {
        case sendMessage = "sendIconEnable"
        case closeReply = "grayCloseIcon"
        case membersCount = "membersCountIcon"
        
        case emptyStateMessage = "emptyStateMessage"
        case bannedFromChatIcon = "chatGroupBanned"
        case greyRetryIcon = "greyRetryIcon"
        case chatAvatarProfilePlaceholder = "chatAvatarProfilePlaceholder"
        case mentionAll = "mentionAll"
        case messageBubbleAddReactionIcon = "messageBubbleAddReactionIcon"
        case messageReactionNotFound = "messageReactionNotFound"
        case heartReactionIcon = "heartReactionIcon"
        case chatAvatarPlaceholder = "chatAvatarPlaceholder"
        case messageErrorIcon = "messageErrorIcon"
        
        case redTrashIcon = "redTrashIcon"
        case replyIcon = "replyIcon"
        case copyIcon = "copyIcon"
        case redFlagIcon = "redFlagIcon"
        case mutedIcon = "mutedIcon"
        case unknownReaction = "reactionUnknown"
        case sendActionIcon = "sendActionIcon"

        // Chat v4
        case videoPlayButtonIcon = "chatVideoPlayButton"
        case videoReplyPlayIcon = "chatVideoReplyPlay"
        case openMediaSectionIcon = "chatOpenMediaSection"
        case closeMediaSectionIcon = "chatCloseMediaSection"
        case sendDisabledIcon = "sendIconDisable"
        case editMessageIcon = "chatEditMessageIcon"
        case saveImageIcon = "chatSaveImageIcon"
        case previewDeletedMessageIcon = "chatPreviewDeletedMessage"
        case previewImageMessageIcon = "chatPreviewImageMessage"
        case previewVideoMessageIcon = "chatPreviewVideoMessage"
        case imagePlaceholderIcon = "chatImagePlaceholder"
        case deletedUserAvatarIcon = "chatDeletedUserAvatar"
        case roomMentionIcon = "chatRoomMention"
        case seeMoreArrowIcon = "chatSeeMoreArrow"
        case mediaMessageErrorIcon = "chatMediaMessageError"

        // Headers / nav
        case backButtonIcon = "chatBackButton"
        case circularBackButtonIcon = "chatCircularBackButton"
        case ellipsisIcon = "chatEllipsis"
        case closeButtonIcon = "chatCloseButton"
        case navSearchIcon = "chatNavSearch"
        case searchButtonIcon = "chatSearchButton"
        case grayCloseIcon = "chatGrayClose"

        // Mute / flag / block
        case muteIcon = "chatMute"
        case unmuteIcon = "chatUnmute"
        case flagIcon = "chatFlag"
        case unflagIcon = "chatUnflag"
        case blockUserIcon = "chatBlockUser"
        case manageBlockedIcon = "chatManageBlocked"

        // Avatar placeholders
        case userAvatarPlaceholderIcon = "chatUserAvatarPlaceholder"
        case groupAvatarPlaceholderIcon = "chatGroupAvatarPlaceholder"
        case privateChannelIcon = "chatPrivateChannelIcon"

        // Camera
        case cameraIcon = "chatCamera"
        case cameraButtonIcon = "chatCameraButton"

        // Group / members
        case createGroupIcon = "chatCreateGroup"
        case createGroupPrivateIcon = "chatCreateGroupPrivate"
        case createGroupPublicIcon = "chatCreateGroupPublic"
        case imageButtonIcon = "chatImageButton"
        case addMemberIcon = "chatAddMember"
        case addImageIcon = "chatAddImage"
        case plusIcon = "chatPlus"
        case groupMembersIcon = "chatGroupMembers"
        case mutedMemberIcon = "chatMutedMember"
        case threeDotVerticalIcon = "chatThreeDotVertical"
        case searchUserIcon = "chatSearchUser"
        case searchNotFoundIcon = "chatSearchNotFound"

        // Archived / home / search
        case archivedMenuIcon = "chatArchivedMenu"
        case archivedEmptyIcon = "chatArchivedEmpty"
        case homeOptionIcon = "chatHomeOption"
        case createButtonIcon = "chatCreateButton"
        case chatCreationButton = "chatCreationButton"
        case emptyStateIcon = "chatEmptyState"
        case startSearchIcon = "chatStartSearch"
        case searchErrorIcon = "chatSearchError"
        // Arrows / misc
        case downArrowIcon = "chatDownArrow"
        case rightArrowIcon = "chatRightArrow"
        case checkmarkIcon = "chatCheckmark"
        case linkBlueIcon = "chatLinkBlue"

        // Bubble actions / message screen
        case banMemberButtonIcon = "chatBanMemberButton"
        case moderatorBadgeIcon = "chatModeratorBadge"
        case deletedMessageIcon = "chatDeletedMessageIcon"
        case errorMessageIcon = "chatErrorMessage"
        case muteMemberButtonIcon = "chatMuteMemberButton"
        case unmuteMemberButtonIcon = "chatUnmuteMemberButton"
        case messageCopyIcon = "chatMessageCopy"
        case linkPreviewErrorIcon = "chatLinkPreviewError"
        case promoteMemberButtonIcon = "chatPromoteMemberButton"
        case removeMemberButtonIcon = "chatRemoveMemberButton"
        case replyButtonIcon = "chatReplyMessage"
        case replyMessageActionIcon = "chatReplyButton"
        case reportMessageErrorIcon = "chatReportMessageError"
        case reportUserButtonIcon = "chatReportUserButton"
        case unreportUserButtonIcon = "chatUnreportUserButton"

        // Group settings
        case editMemberPermissionIcon = "chatEditMemberPermission"
        case editGroupNotificationIcon = "chatEditGroupNotification"
        case editGroupProfileIcon = "chatEditGroupProfile"
        case groupMemberListButtonIcon = "chatGroupMemberListButton"
        case bannedMemberNotFoundIcon = "chatBannedMemberNotFound"
        case channelArchiveIcon = "chatChannelArchive"
        case channelUnarchiveIcon = "chatChannelUnarchive"
        case archiveBadgeIcon = "chatArchiveBadge"
    }
    
    // MARK: Social
    case searchIcon = "searchIcon"
    case plusIcon = "plusIcon"
    case emptyNewsFeedIcon = "emptyNewsFeedIcon"
    case endOfFeedCheckIcon = "endOfFeedCheckIcon"
    case exploreIcon = "exploreIcon"
    case arrowIcon = "arrowIcon"
    case likeActionIcon = "likeActionIcon"
    case commentActionIcon = "commentActionIcon"
    case shareActionIcon = "shareActionIcon"
    case videoControlIcon = "videoControlIcon"
    case watchAgainIcon = "watchAgainIcon"
    case circleCloseIcon = "circleCloseIcon"
    case previewLinkDefaultIcon = "previewLinkDefaultIcon"
    case triangleErrorIcon = "triangleErrorIcon"
    case createPostMenuIcon = "createPostMenuIcon"
    case createStoryMenuIcon = "createStoryMenuIcon"
    case createPollMenuIcon = "createPollMenuIcon"
    case createLivestreamMenuIcon = "createLivestreamMenuIcon"
    case createClipMenuIcon = "createClipMenuIcon"
    case createEventMenuIcon = "createEventMenuIcon"
    case cameraAttatchmentIcon = "cameraAttatchmentIcon"
    case photoAttatchmentIcon = "photoAttatchmentIcon"
    case videoAttatchmentIcon = "videoAttatchmentIcon"
    case attatchmentIcon = "attatchmentIcon"
    case downArrowIcon = "downArrowIcon"
    case viewMoreReplyArrowIcon = "viewMoreReplyArrowIcon"
    case noSearchableIcon = "noSearchableIcon"
    case defaultSearchIcon = "defaultSearchIcon"
    case mediaUploadErrorIcon = "mediaUploadErrorIcon"
    case starIcon = "starIcon"
    case infoIcon = "infoIcon"
    case amityIcWarningDocument = "amityIcWarningDocument"
    case adAvatarPlaceholder = "adAvatarPlaceholder"
    case upArrowIcon = "upArrowIcon"
    case communityProfilePlaceholder = "communityProfilePlaceholder"
    case communityFeedIcon = "communityFeedIcon"
    case communityPinIcon = "communityPinIcon"
    case communityImageFeedIcon = "imageFeedIcon"
    case communityVideoFeedIcon = "videoFeedIcon"
    case communityAnnouncementBadge = "communityAnnouncementBadge"
    case communityPinBadge = "communityPinBadge"
    case communityProfileEmptyPostIcon = "communityProfileEmptyPostIcon"
    case communityProfileEmptyImageIcon = "communityProfileEmptyImageIcon"
    case communityProfileEmptyVideoIcon = "communityProfileEmptyVideoIcon"
    case communityProfileEmptyClipIcon = "emptyClipIcon"
    case communityPendingPostIcon = "communityPendingPostIcon"
    case tickIcon = "tickIcon"
    case communityCategoryPlaceholder = "categoriesPlaceholder"
    case communityPlaceholder = "communityPlaceholder"
    case communityThumbnail = "communityThumbnail"
    case communityThumbnailIcon = "communityThumbnailIcon"
    case emptyStateExplore = "emptyStateExplore"
    case communityNotFoundIcon = "communityNotFoundIcon"
    case pendingInvitationIcon = "pendingInvitationIcon"
    case videoNotAvailableIcon = "videoNotAvailableIcon"
    case imageNotAvailableIcon = "imageNotAvailableIcon"
    case inviteUserIcon = "inviteUserIcon"

    case brandBadge = "brandBadgeIcon"
    case globeIcon = "globeIcon"
    case globePrivateIcon = "globePrivateIcon"
    case checkboxIcon = "checkBoxIcon"
    case penIcon = "penIcon"
    case memberIcon = "memberIcon"
    case notificationIcon = "notificationIcon"
    case postPermissionIcon = "postPermissionIcon"
    case cameraIcon = "cameraIcon"
    case communityMemberIcon = "communityMemberIcon"
    case communityModeratorIcon = "communityModeratorIcon"
    case postMenuIcon = "postMenuIcon"
    case commentMenuIcon = "commentMenuIcon"
    case emptyPendingPostIcon = "emptyPendingPostIcon"
    case livestreamPlaceholder = "livestreamPlaceholder"
    case livestreamPlaceholderGray = "livestreamPlaceholderGray"
    case livestreamErrorIcon = "livestreamErrorIcon"
    case livestreamPauseIcon = "livestreamPauseIcon"
    case livestreamReconnectingIcon = "livestreamReconnectingIcon"
    case livestreamImpressionIcon = "livestreamImpressionIcon"
    case pendingUserFollowRequestIcon = "pendingUserFollowRequestIcon"
    case followingUserIcon = "followingUserIcon"
    case unfollowingUserIcon = "unfollowingUserIcon"
    case blockUserIcon = "blockUserIcon"
    case unblockUserIcon = "unblockUserIcon"
    case privateFeedIcon = "privateFeedIcon"
    case blockedFeedIcon = "blockedFeedIcon"
    case listRadioIcon = "listRadioIcon"
    case pollRadioIcon = "pollRadioIcon"
    case pollCheckboxIcon = "pollCheckboxIcon"
    case pollImageExpandIcon = "pollImageExpandIcon"
    case checkMarkIcon = "checkMarkIcon"
    
    case bellIcon = "bellIcon"
    case emptyNotificationList = "notificationTrayEmptyIcon"
    case noInternetIcon = "noInternetIcon"
    case reportSuccessIcon = "reportSuccessIcon"
    
    case cancelRequestIcon = "cancelRequestIcon"
    case clipFlashIcon = "clipFlashButton"
    case clipThumbnailIcon = "clipThumbnailIcon"
    
    case clipVideoStartButton = "clipVideoStartButton"
    case clipVideoStopButton = "clipVideoStopButton"
    
    case rightArrowIcon = "rightArrowIcon"
    
    case emptyClipFeedIcon = "emptyClipFeedIcon"
    
    case clipCommentIcon = "clipCommentIcon"
    case clipMuteIcon = "clipMuteIcon"
    case clipReactionIcon = "clipReactionIcon"
    case clipReactIconLike = "clipReactIconLike"
    case clipUnmuteIcon = "clipUnmuteIcon"
    
    case viewPostIcon = "viewPostIcon"
    case clipLoadingErrorIcon = "clipLoadingErrorIcon"
    case clipFeedCameraIcon = "clipFeedCameraIcon"
    case clipDeletedIcon = "clipDeletedIcon"
    case clipGlobeIcon = "clipGlobeIcon"
    case blindIcon = "blindIcon"
    
    case shareToIcon = "shareToIcon"
    case copyLinkIcon = "copyLinkIcon"
    case communityInformationIcon = "communityInformationIcon"
    
    case textPollOption = "textPollOption"
    case textPollOptionSelected = "textPollOptionSelected"
    case imagePollOption = "imagePollOption"
    case imagePollOptionSelected = "imagePollOptionSelected"
    case pollImageNotAvailableIcon = "pollImageNotAvailableIcon"
    case externalPlatformIcon = "externalPlatformIcon"
    case eventLocationIcon = "eventLocationIcon"
    case mediaFeedIcon = "mediaFeedIcon"
    case eventEmptyStateIcon = "eventEmptyStateIcon"
    case eventImagePlaceholder = "eventImagePlaceholder"
    case eventHostBadge = "eventHostBadge"
    case eventDiscussionTabIcon = "eventDiscussionTabIcon"
    case copyTextIcon = "copyTextIcon"
    case eventAddToCalendarIcon = "eventAddToCalendarIcon"
    case addToCalendarButtonIcon = "addToCalendarButtonIcon"
    case communityPeopleIcon = "communityPeopleIcon"
    case eventAttendeeIcon = "eventAttendeeIcon"
    case eventRSVPBellIcon = "eventRSVPBellIcon"
    case eventGoingIcon = "eventGoingIcon"
    case eventNotGoingIcon = "eventNotGoingIcon"
    case tagIcon = "tagIcon"
    case productTagFilledIcon = "productTagFilledIcon"
    case livestreamPostPlayerActionButton = "livestream_post_player_action_button"
    case postPlayerActionButton = "video_post_player_action_button"
    case notiLiveBadge = "noti_live_badge"
    
    // Livestream icons
    enum LiveStream: String, ImageResourceProvider {
        case shutterButtonEnabled = "ic_stream_button"
        case shutterButtonDisabled = "ic_stream_button_disabled"
        case targetSelectionArrow = "ic_arrow_down"
        case close = "ic_close"
        case thumbnail = "ic_thumbnail"
        case switchCamera = "ic_camera_flip"
        case disabledChatIcon = "disabledChatIcon"
        case mic = "micIcon"
        case unmuteMic = "unmuteMicIcon"
        
        case terminatedPageStreamer = "livestream_terminated_streaming"
        case terminatedPageWatcher = "livestream_terminated_watching"
        case terminatedContentViewer = "livestream_terminated_trash"
        case terminatedContentPlayback = "livestream_terminated_block"
        case menu = "livestreamMenuIcon"
        case hostIcon = "streamHostIcon"
        case leaveIcon = "leaveIcon"
        case productTaggingIcon = "livestreamProductTaggingIcon"
        case emptyProductTaggingIcon = "emptyProductTaggingIcon"
        case productTagImagePlaceholderIcon = "productTagImagePlaceholderIcon"
        case livestreamPinProductIcon = "livestreamPinProductIcon"
        case livestreamFilledPinProductIcon = "livestreamFilledPinProductIcon"
        case pinnedLivestreamMessage = "pinned_livestream_message"
        case unpinnedLivestreamMessage = "unpinned_livestream_message"
        case livestreamAddThumbnailButtonIcon = "livestreamAddThumbnailButtonIcon"
        case playIcon = "ic_play"
        case pauseIcon = "ic_pause"
        case backward10s = "ic_arrow_rotate_left_10_r"
        case forward10s = "ic_arrow_rotate_right_10_r"
    }
    
    enum Reaction: String, ImageResourceProvider {
        case like = "messageReactionLike"
        case love = "messageReactionHeart"
        case grinning = "messageReactionGrinning"
        case fire = "messageReactionFire"
        case sad = "messageReactionSad"
    }

    func getURL() -> URL {
        let path = AmityUIKit4Manager.bundle.path(forResource: self.rawValue, ofType: ".svg")
        return URL(fileURLWithPath: path ?? "")
    }
    
    func getImage() -> UIImage? {
        return AmityIcon.loadImage(name: self.rawValue)
    }
    
    func getImageResource() -> ImageResource {
        return AmityIcon.loadImageResource(name: self.rawValue)
    }
    
    static func getImage(named: String) -> UIImage? {
        return AmityIcon.loadImage(name: named)
    }
    
    static func getImageResource(named: String) -> ImageResource {
        return AmityIcon.loadImageResource(name: named)
    }
    
    // MARK: - Centralized Image Loading Helpers
    
    /// Loads an image from UIKit4 bundle first, falls back to custom asset bundle
    /// - Parameter named: The image name
    /// - Returns: UIImage if found, nil otherwise
    static func loadImage(name: String) -> UIImage? {
        // First try UIKit4 bundle
        if let image = UIImage(named: name, in: AmityUIKit4Manager.bundle, compatibleWith: nil) {
            return image
        }
        // Fallback to custom asset bundle if available
        if let customBundle = AmityUIKit4Manager.customAssetBundle {
            return UIImage(named: name, in: customBundle, compatibleWith: nil)
        }
        
        return UIImage(named: name, in: AmityUIKit4Manager.bundle, compatibleWith: nil)
    }
    
    /// Loads an ImageResource from UIKit4 bundle first, falls back to custom asset bundle
    /// - Parameter named: The image name
    /// - Returns: ImageResource from the appropriate bundle
    static func loadImageResource(name: String) -> ImageResource {
        // First try UIKit4 bundle
        if UIImage(named: name, in: AmityUIKit4Manager.bundle, compatibleWith: nil) != nil {
            return ImageResource(name: name, bundle: AmityUIKit4Manager.bundle)
        }
        // Fallback to custom asset bundle if available
        if let customBundle = AmityUIKit4Manager.customAssetBundle,
           UIImage(named: name, in: customBundle, compatibleWith: nil) != nil {
            return ImageResource(name: name, bundle: customBundle)
        }
        // If not found anywhere, still return UIKit4 bundle (will show placeholder/missing image)
        return ImageResource(name: name, bundle: AmityUIKit4Manager.bundle)
    }
    
}

protocol ImageResourceProvider: RawRepresentable {
    
    var imageResource: ImageResource { get }
}

extension ImageResourceProvider where Self.RawValue == String {
    
    var imageResource: ImageResource {
        AmityIcon.loadImageResource(name: self.rawValue)
    }
    
    var image: UIImage? {
        AmityIcon.loadImage(name: self.rawValue)
    }
}
