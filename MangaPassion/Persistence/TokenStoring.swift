//
//  TokenStoring.swift
//  MangaPassion
//
import Foundation

protocol TokenStoring {
    func save(_ token: String)
    func load() -> String?
    func delete()
}

extension KeychainTokenStore: TokenStoring {}
