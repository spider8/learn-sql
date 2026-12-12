import Foundation

/// Os dois idiomas do app. Conteúdo, interface e mensagens dos corretores seguem o escolhido; o
/// banco, o SQL e o progresso do aluno são os mesmos nos dois.
public enum AppLanguage: String, CaseIterable, Codable, Sendable, Identifiable {
    case en
    case pt

    public var id: String { rawValue }

    /// O nome no menu Idioma, escrito no próprio idioma.
    public var displayName: String {
        switch self {
        case .en: "English"
        case .pt: "Português (Brasil)"
        }
    }

    public var locale: Locale {
        switch self {
        case .en: Locale(identifier: "en_US")
        case .pt: Locale(identifier: "pt_BR")
        }
    }

    public var appName: String { t("Learn SQL", "SQL a fundo") }

    public func t(_ en: String, _ pt: String) -> String {
        self == .en ? en : pt
    }

    static let defaultsKey = "appLanguage"

    /// `-lang en|pt` nesta execução; senão a escolha salva pelo menu Idioma; senão o primeiro idioma
    /// preferido do sistema: português de qualquer região dá português, o resto dá inglês.
    public static var current: AppLanguage {
        let defaults = UserDefaults.standard
        for key in ["lang", defaultsKey] {
            if let raw = defaults.string(forKey: key), let lang = AppLanguage(rawValue: raw.lowercased()) { return lang }
        }
        return system(preferred: Locale.preferredLanguages)
    }

    public static func system(preferred: [String]) -> AppLanguage {
        guard let first = preferred.first else { return .en }
        return Locale.Language(identifier: first).languageCode == .portuguese ? .pt : .en
    }

    /// A localização que o AppKit usa nos menus que ele mesmo monta (Editar, Janela, Ocultar, Encerrar).
    var appleLanguage: String { t("en", "pt-BR") }

    /// Salva a escolha. Os menus do sistema só a seguem na próxima abertura: o AppKit lê
    /// `AppleLanguages` uma vez, quando o app começa.
    public func save() {
        UserDefaults.standard.set(rawValue, forKey: Self.defaultsKey)
        UserDefaults.standard.set([appleLanguage], forKey: "AppleLanguages")
    }

    /// Na abertura: `-lang` também vale para os menus do sistema naquela execução, sem salvar nada.
    public static func applyLaunchArgument() {
        let defaults = UserDefaults.standard
        guard let raw = defaults.volatileDomain(forName: UserDefaults.argumentDomain)["lang"] as? String,
              let lang = AppLanguage(rawValue: raw.lowercased()) else { return }
        var arguments = defaults.volatileDomain(forName: UserDefaults.argumentDomain)
        arguments["AppleLanguages"] = [lang.appleLanguage]
        defaults.setVolatileDomain(arguments, forName: UserDefaults.argumentDomain)
    }
}
