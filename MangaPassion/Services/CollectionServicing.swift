//
//  CollectionServicing.swift
//  MangaPassion
//
import Foundation

protocol CollectionServicing {
    func addOrUpdate(_ request: UserMangaCollectionRequest, token: String) async throws
    func fetchCollection(token: String) async throws -> [CollectionEntry]
    func remove(mangaID: Int, token: String) async throws
}

extension CollectionService: CollectionServicing {}
