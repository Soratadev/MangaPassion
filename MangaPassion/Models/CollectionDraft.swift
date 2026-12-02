import Foundation

struct CollectionDraft: Equatable {
    var volumesOwned: Set<Int> = []
    var readingVolume = 0
    var completeCollection = false

    init() {}

    init(entry: CollectionEntry) {
        volumesOwned = Set(entry.volumesOwned)
        readingVolume = entry.readingVolume ?? 0
        completeCollection = entry.completeCollection
    }

    mutating func setVolume(_ volume: Int, owned: Bool) {
        if owned {
            volumesOwned.insert(volume)
        } else {
            volumesOwned.remove(volume)
        }
    }

    func lastSelectableVolume(publishedVolumes: Int?) -> Int {
        let highestKnown = max(volumesOwned.max() ?? 0, readingVolume)
        if let publishedVolumes {
            return max(publishedVolumes, highestKnown, 1)
        }
        return max(highestKnown + 10, 20)
    }

    func request(mangaID: Int) -> UserMangaCollectionRequest {
        UserMangaCollectionRequest(
            manga: mangaID,
            completeCollection: completeCollection,
            volumesOwned: volumesOwned.sorted(),
            readingVolume: readingVolume > 0 ? readingVolume : nil
        )
    }
}
