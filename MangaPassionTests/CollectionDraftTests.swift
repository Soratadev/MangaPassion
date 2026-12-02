import Testing
@testable import MangaPassion

struct CollectionDraftTests {

    @Test func savingWithoutEditingKeepsTheExactVolumes() async throws {
        let fake = FakeCollectionService()
        let viewModel = CollectionViewModel(service: fake)
        let entry = CollectionEntry.sample(volumesOwned: [1, 3, 7], readingVolume: 7)

        let draft = CollectionDraft(entry: entry)
        await viewModel.save(draft.request(mangaID: entry.manga.id), token: "t")

        #expect(fake.addedRequest?.volumesOwned == [1, 3, 7])
        #expect(fake.addedRequest?.readingVolume == 7)
        #expect(fake.addedRequest?.completeCollection == false)
    }

    @Test func editingOneVolumeLeavesTheOthersUntouched() {
        var draft = CollectionDraft(entry: .sample(volumesOwned: [1, 3, 7]))

        draft.setVolume(5, owned: true)
        draft.setVolume(3, owned: false)

        #expect(draft.request(mangaID: 1).volumesOwned == [1, 5, 7])
    }

    @Test func ownedVolumesAreAlwaysSelectable() {
        let draft = CollectionDraft(entry: .sample(volumesOwned: [1, 3, 7], readingVolume: 2))

        #expect(draft.lastSelectableVolume(publishedVolumes: 5) == 7)
        #expect(draft.lastSelectableVolume(publishedVolumes: nil) == 20)
    }
}
