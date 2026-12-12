import Foundation

public enum ResourceLocator {
    /// A pasta Resources: dentro do .app, ou a do repositório quando o binário roda solto
    /// (testes, `swift run`).
    public static var directory: URL {
        if let bundled = Bundle.main.resourceURL,
           FileManager.default.fileExists(atPath: bundled.appendingPathComponent("database.json").path) {
            return bundled
        }
        return repositoryResources
    }

    /// O conteúdo do curso num idioma: `Resources/en` ou `Resources/pt` (guia, exercícios, labs).
    public static func content(_ language: AppLanguage) -> URL {
        directory.appendingPathComponent(language.rawValue)
    }

    static var repositoryResources: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent() // Content
            .deletingLastPathComponent() // SQLCore
            .deletingLastPathComponent() // Sources
            .deletingLastPathComponent() // root
            .appendingPathComponent("Resources")
    }
}
