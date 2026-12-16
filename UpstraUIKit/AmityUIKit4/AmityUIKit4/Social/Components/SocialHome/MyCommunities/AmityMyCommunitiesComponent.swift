//
//  AmityMyCommunitiesComponent.swift
//  AmityUIKit4
//
//  Created by Zay Yar Htun on 5/8/24.
//

import SwiftUI
import AmitySDK
import Combine

public struct AmityMyCommunitiesComponent: AmityComponentView {
    @EnvironmentObject public var host: AmitySwiftUIHostWrapper
    
    public var pageId: PageId?
    
    public var id: ComponentId {
        .myCommunitiesComponent
    }
    
    @StateObject private var viewConfig: AmityViewConfigController
    @StateObject private var viewModel = AmityMyCommunitiesComponentViewModel()
    
    public init(pageId: PageId? = nil) {
        self.pageId = pageId
        self._viewConfig = StateObject(wrappedValue: AmityViewConfigController(pageId: pageId, componentId: .myCommunitiesComponent))
    }
    
    @State private var isRefreshing = false
    private let pullToRefreshThreshold: CGFloat = 70
    
    // Same pull-to-refresh as the Explore tab next to it: `.refreshable` on a ScrollView
    // needs iOS 16, and the two tabs should look alike.
    public var body: some View {
        ScrollView {
            ZStack(alignment: .top) {
                GeometryReader { geometry in
                    Color.clear
                        .frame(height: UIScreen.main.bounds.height * 0.5)
                        .onChange(of: geometry.frame(in: .named("myCommunitiesScrollView")).origin.y) { offset in
                            guard offset > pullToRefreshThreshold, !isRefreshing else { return }
                            isRefreshing = true
                            Task { @MainActor in
                                await viewModel.refresh()
                                isRefreshing = false
                            }
                        }
                }
                
                ProgressView()
                    .frame(width: isRefreshing ? 20 : 0, height: isRefreshing ? 20 : 0)
                    .scaleEffect(isRefreshing ? 1 : 0)
                    .padding(.bottom, isRefreshing ? 8 : 0)
                    .opacity(isRefreshing ? 1 : 0)
                    .animation(.easeIn, value: isRefreshing)
                
                communityList
                    .padding(.top, isRefreshing ? 36 : 0)
                    .animation(.linear, value: isRefreshing)
            }
        }
        .coordinateSpace(name: "myCommunitiesScrollView")
        .background(Color(viewConfig.theme.backgroundColor))
        .updateTheme(with: viewConfig)
        .onAppear {
            viewModel.loadCommunities()
        }
    }

    private var communityList: some View {
        LazyVStack(spacing: 0) {
            HStack(spacing: 16) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(viewConfig.theme.baseColorShade4))
                    .frame(size: CGSize(width: 80, height: 80))
                    .clipped()
                    .overlay(
                        Image(AmityIcon.plusIcon.imageResource)
                            .renderingMode(.template)
                            .foregroundColor(Color(viewConfig.theme.baseColor))
                    )
                
                Text(AmityLocalizedStringSet.Social.communitySetupCreateButton.localizedString)
                    .applyTextStyle(.bodyBold(Color(viewConfig.theme.baseColor)))
                    .lineLimit(1)
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color(viewConfig.theme.backgroundColor))
            .onTapGesture {
                AmityUIKitManagerInternal.shared.behavior.myCommunitiesComponentBehavior?.goToCommunitySetupPage(context: .init(component: self))
            }
            
            if viewModel.loadingStatus == .loading && viewModel.communities.isEmpty {
                ForEach(0..<8, id: \.self) { _ in
                    CommunityCellSkeletonView()
                }
            } else {
                ForEach(Array(viewModel.communities.enumerated()), id: \.element.communityId) { index, community in
                    VStack {
                        let model = AmityCommunityModel(object: community)
                        CommunityCellView(community: model, pageId: pageId, componentId: id)
                    }
                    .onTapGesture {
                        let context = AmityMyCommunitiesComponentBehavior.Context(component: self, communityId: community.communityId)
                        AmityUIKitManagerInternal.shared.behavior.myCommunitiesComponentBehavior?.goToCommunityProfilePage(context: context)
                    }
                    .onAppear {
                        if index == viewModel.communities.count - 1 {
                            viewModel.loadMore()
                        }
                    }
                    
                }
            }
        }
        .background(Color(viewConfig.theme.backgroundColor))
    }
}

class AmityMyCommunitiesComponentViewModel: ObservableObject {
    @Published var communities: [AmityCommunity] = []
    @Published var loadingStatus: AmityLoadingStatus = .loading
    private let communityManager = CommunityManager()
    private var communityCollection: AmityCollection<AmityCommunity>
    private var cancellable: AnyCancellable?
    private var loadingCancellable: AnyCancellable?

    init() {
        communityCollection = communityManager.getCommunities(filter: .userIsMember)
    }

    func loadCommunities() {
        loadingCancellable = communityCollection.$loadingStatus
            .sink(receiveValue: { [weak self] status in
                self?.loadingStatus = status
            })

        // A fresh query starts empty while it loads; keep the current list on screen
        // until it lands, so a refresh doesn't flash the skeleton.
        cancellable = communityCollection.$snapshots
            .combineLatest(communityCollection.$loadingStatus)
            .sink { [weak self] communities, status in
                guard let self else { return }
                if communities.isEmpty && status == .loading && !self.communities.isEmpty { return }
                self.communities = communities
            }
    }

    /// Pull-to-refresh: a new query fetches the member list again from the server, so a
    /// community the user was added to on another device shows up.
    @MainActor
    func refresh() async {
        communityCollection = communityManager.getCommunities(filter: .userIsMember)
        loadCommunities()
        try? await Task.sleep(nanoseconds: 3_000_000_000)
    }
    
    func loadMore() {
        if communityCollection.hasNext {
            communityCollection.nextPage()
        }
    }
}
