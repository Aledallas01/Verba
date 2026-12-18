import Foundation
import SwiftData

/// Una voce della cronologia: la situazione raccontata e la risposta in latino.
@Model
final class Responsum {
    var situation: String = ""
    var title: String = ""
    var latin: String = ""
    var pronunciation: String = ""
    var translation: String = ""
    var meaning: String = ""
    var source: String = ""
    var tone: String = ""
    var isFavorite: Bool = false
    var createdAt: Date = Date.now

    init(
        situation: String,
        title: String,
        latin: String,
        pronunciation: String,
        translation: String,
        meaning: String,
        source: String,
        tone: String,
        createdAt: Date = .now
    ) {
        self.situation = situation
        self.title = title
        self.latin = latin
        self.pronunciation = pronunciation
        self.translation = translation
        self.meaning = meaning
        self.source = source
        self.tone = tone
        self.createdAt = createdAt
    }

    var shareText: String {
        """
        \(latin)
        🗣 \(pronunciation)
        «\(translation)»
        — \(source)
        """
    }
}

/// Il registro con cui rispondere.
enum Tone: String, CaseIterable, Identifiable {
    case elegante = "Elegante"
    case ironico = "Ironico"
    case tagliente = "Tagliente"
    case saggio = "Saggio"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .elegante: "crown"
        case .ironico: "theatermasks"
        case .tagliente: "bolt"
        case .saggio: "book.closed"
        }
    }

    var promptHint: String {
        switch self {
        case .elegante: "raffinato, nobile e cortese, ma con classe"
        case .ironico: "ironico e spiritoso, con una punta di sarcasmo bonario"
        case .tagliente: "pungente e diretto, una stoccata memorabile ma mai volgare"
        case .saggio: "saggio e filosofico, come un consiglio di uno stoico"
        }
    }
}
