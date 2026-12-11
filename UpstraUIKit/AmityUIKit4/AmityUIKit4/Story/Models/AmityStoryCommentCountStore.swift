//
//  AmityStoryCommentCountStore.swift
//  AmityUIKit4
//

import Foundation

/// Story comment counts that the user changed on this device and the SDK does not show yet.
///
/// The SDK story row does not go down when the user deletes a story comment. The story page shows
/// the expected count from this store until the SDK count moves away from the baseline. The SDK count
/// moves when the SDK changes it locally (add) or when the refreshed story arrives from the server.
/// Then the entry is removed and the SDK count shows again, so nothing is counted twice.
///
/// Use it on the main thread only.
final class AmityStoryCommentCountStore: ObservableObject {

    struct Entry: Equatable {
        let baseline: Int
        let expected: Int
    }

    static let shared = AmityStoryCommentCountStore()

    @Published private(set) var entries: [String: Entry] = [:]
    private var lastSdkCounts: [String: Int] = [:]

    private init() {}

    /// The count to show: the expected count while an entry exists, otherwise the SDK count.
    func displayCount(storyId: String, sdkCount: Int) -> Int {
        entries[storyId]?.expected ?? sdkCount
    }

    /// The story list reports each SDK count it loads. An entry is removed when the SDK count moves.
    func onSdkCount(storyId: String, sdkCount: Int) {
        lastSdkCounts[storyId] = sdkCount
        if let entry = entries[storyId], entry.baseline != sdkCount {
            entries[storyId] = nil
        }
    }

    /// Read before the SDK call. Returns nil when the story list has not loaded this story.
    func baseline(for storyId: String) -> Int? {
        entries[storyId]?.baseline ?? lastSdkCounts[storyId]
    }

    /// Call after a successful add (+1) or delete (-1), with the baseline read before the SDK call.
    func onCommentCountChanged(storyId: String, baseline: Int, delta: Int) {
        let entry = entries[storyId] ?? Entry(baseline: baseline, expected: baseline)
        let updated = Entry(baseline: entry.baseline, expected: max(0, entry.expected + delta))
        // The SDK already moved away from the baseline, so its count is up to date.
        if lastSdkCounts[storyId] != updated.baseline {
            entries[storyId] = nil
        } else {
            entries[storyId] = updated
        }
    }

    /// Remove every entry, for example when the story page closes. The last SDK counts are kept:
    /// the next story page reports fresh ones as it loads, and a page that opens before this runs
    /// still needs them.
    func clearAll() {
        entries.removeAll()
    }
}
