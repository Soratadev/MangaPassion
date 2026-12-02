//
//  CollectionSection.swift
//  MangaPassion
//
//  Created by Alejandro Ortega García on 08/09/2026.
//
import SwiftUI

struct CollectionSection: View {
    let manga: Manga

    @Environment(SessionViewModel.self) private var session
    @Environment(CollectionViewModel.self) private var collection
    @State private var draft = CollectionDraft()
    @State private var isSaving = false

    private var existingEntry: CollectionEntry? {
        collection.entry(forMangaID: manga.id)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("My Collection").font(.headline)

            DisclosureGroup("Volumes owned: \(draft.volumesOwned.count)") {
                volumeGrid
            }
            Stepper("Reading volume: \(draft.readingVolume)", value: $draft.readingVolume, in: 0...lastVolume)
            Toggle("I own the complete collection", isOn: $draft.completeCollection)

            Button(existingEntry == nil ? "Add to my collection" : "Update") {
                Task { await save() }
            }
            .disabled(isSaving || !collection.canSave)

            if existingEntry != nil {
                Button("Remove from my collection", role: .destructive) {
                    Task { await remove() }
                }
            }

            if let errorMessage = collection.errorMessage {
                Text(errorMessage).foregroundStyle(.red).font(.caption)
            }

            if !collection.hasLoaded && !collection.isLoading {
                Button("Retry") {
                    Task { await reload() }
                }
            }
        }
        .task(id: existingEntry) {
            if let entry = existingEntry {
                draft = CollectionDraft(entry: entry)
            }
        }
    }

    private var lastVolume: Int {
        draft.lastSelectableVolume(publishedVolumes: manga.volumes)
    }

    private var volumeGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 48))], spacing: 8) {
            ForEach(1...lastVolume, id: \.self) { volume in
                Toggle("\(volume)", isOn: ownership(of: volume))
                    .toggleStyle(.button)
            }
        }
    }

    private func ownership(of volume: Int) -> Binding<Bool> {
        Binding(
            get: { draft.volumesOwned.contains(volume) },
            set: { draft.setVolume(volume, owned: $0) }
        )
    }

    private func reload() async {
        await session.renewPendingSession()
        guard let token = session.token else { return }
        await collection.loadCollection(token: token)
    }

    private func save() async {
        guard let token = session.token else { return }
        isSaving = true
        await collection.save(draft.request(mangaID: manga.id), token: token)
        isSaving = false
    }

    private func remove() async {
        guard let token = session.token else { return }
        await collection.remove(mangaID: manga.id, token: token)
        if existingEntry == nil {
            draft = CollectionDraft()
        }
    }
}
