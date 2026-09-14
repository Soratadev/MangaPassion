//
//  MangaDetailColumn.swift
//  MangaPassion
//
import SwiftUI

struct MangaDetailColumn: View {
    let manga: Manga?

    var body: some View {
        NavigationStack {
            Group {
                if let manga {
                    MangaDetailView(manga: manga)
                } else {
                    ContentUnavailableView("Select a manga", systemImage: "book.closed")
                }
            }
            .navigationDestination(for: Manga.self) { manga in
                MangaDetailView(manga: manga)
            }
            .navigationDestination(for: Author.self) { author in
                AuthorDetailView(author: author)
            }
        }
    }
}
