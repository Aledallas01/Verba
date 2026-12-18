import Foundation
import FoundationModels
import Observation

/// Struttura generata direttamente dal modello on-device di Apple Intelligence.
@Generable
struct LatinAnswer {
    @Guide(description: "Titolo breve della situazione in italiano, 3-7 parole, in terza persona, ad esempio 'La prof non mantiene una promessa'.")
    var title: String

    @Guide(description: "Una sola frase in latino classico corretto, da dire in risposta alla situazione. Massimo 12 parole.")
    var latin: String

    @Guide(description: "Come si pronuncia la frase latina, scritta per un parlante italiano: sillabe separate da trattini, sillaba accentata in MAIUSCOLO. Esempio: 'Verba volant, scripta manent' diventa 'VER-ba VO-lant, SCRIP-ta MA-nent'.")
    var pronunciation: String

    @Guide(description: "Traduzione italiana fedele della frase latina.")
    var translation: String

    @Guide(description: "Spiegazione in italiano, 1-2 frasi, di perché questa frase è perfetta per la situazione e come usarla.")
    var meaning: String

    @Guide(description: "Autore e opera se è una citazione autentica (es. 'Seneca, Epistulae ad Lucilium'), oppure 'Composizione originale'. Mai inventare attribuzioni.")
    var source: String
}

@Observable
@MainActor
final class LatinGenerator {
    private(set) var isGenerating = false
    var errorMessage: String?
    private(set) var unavailableMessage: String?

    init() {
        refreshAvailability()
    }

    func refreshAvailability() {
        let availability = SystemLanguageModel.default.availability
        if case .available = availability {
            unavailableMessage = nil
            return
        }
        if case .unavailable(let reason) = availability {
            switch reason {
            case .deviceNotEligible:
                unavailableMessage = "Questo dispositivo non supporta Apple Intelligence. Serve un iPhone 15 Pro o successivo."
            case .appleIntelligenceNotEnabled:
                unavailableMessage = "Attiva Apple Intelligence in Impostazioni › Apple Intelligence e Siri per generare le frasi."
            case .modelNotReady:
                unavailableMessage = "Il modello di Apple Intelligence si sta ancora scaricando. Riprova tra qualche minuto."
            @unknown default:
                unavailableMessage = "Apple Intelligence non è disponibile in questo momento."
            }
        }
    }

    private static let instructions = """
    Sei un latinista esperto, colto e spiritoso. L'utente ti racconta in italiano una situazione \
    della sua vita quotidiana (scuola, amici, famiglia, lavoro). Il tuo compito è dargli UNA frase \
    in latino da pronunciare per rispondere a tono in quella situazione.

    Regole:
    - La frase deve essere in latino corretto, breve, memorabile e adatta al contesto.
    - Preferisci citazioni classiche autentiche (Cicerone, Seneca, Orazio, Virgilio, Ovidio, \
    Catullo, Giovenale, Marziale, Publilio Siro) o motti latini famosi, ma solo se calzano davvero.
    - Se non esiste una citazione adatta, componi tu una frase in buon latino e indica come fonte \
    'Composizione originale'. Non inventare mai autori od opere.
    - La pronuncia è per un italiano: pronuncia scolastica italiana (ae ed oe si leggono 'e', \
    'ti' seguito da vocale si legge 'zi', 'ph' si legge 'f', 'y' si legge 'i'), sillabe separate \
    da trattini, sillaba tonica in MAIUSCOLO.
    - Rispondi sempre in italiano, tranne la frase latina.
    """

    func generate(situation: String, tone: Tone) async -> LatinAnswer? {
        refreshAvailability()
        guard unavailableMessage == nil else { return nil }

        isGenerating = true
        errorMessage = nil
        defer { isGenerating = false }

        let prompt = """
        Situazione: \(situation)

        Tono desiderato della risposta: \(tone.promptHint).
        """

        do {
            let session = LanguageModelSession(instructions: Self.instructions)
            let response = try await session.respond(
                to: prompt,
                generating: LatinAnswer.self,
                options: GenerationOptions(temperature: 0.8)
            )
            return response.content
        } catch let error as LanguageModelSession.GenerationError {
            errorMessage = Self.message(for: error)
        } catch {
            errorMessage = "Qualcosa è andato storto: \(error.localizedDescription)"
        }
        return nil
    }

    private static func message(for error: LanguageModelSession.GenerationError) -> String {
        switch error {
        case .guardrailViolation:
            return "Apple Intelligence ha ritenuto la richiesta non adatta. Prova a descrivere la situazione in modo diverso."
        case .unsupportedLanguageOrLocale:
            return "La lingua del dispositivo non è supportata da Apple Intelligence."
        case .exceededContextWindowSize:
            return "La descrizione è troppo lunga: prova ad accorciarla."
        case .assetsUnavailable:
            return "Il modello non è ancora pronto. Riprova tra poco."
        case .rateLimited, .concurrentRequests:
            return "Troppe richieste: aspetta un attimo e riprova."
        default:
            return "Non sono riuscito a generare la frase. Riprova."
        }
    }
}

extension Responsum {
    convenience init(situation: String, tone: Tone, answer: LatinAnswer) {
        self.init(
            situation: situation,
            title: answer.title,
            latin: answer.latin,
            pronunciation: answer.pronunciation,
            translation: answer.translation,
            meaning: answer.meaning,
            source: answer.source,
            tone: tone.rawValue
        )
    }
}
