import Foundation

enum ApiErro: LocalizedError {
    case naoAutenticado
    case servidor(String)
    case rede(String)

    var errorDescription: String? {
        switch self {
        case .naoAutenticado: return "Sua sessão expirou. Entre de novo."
        case .servidor(let m): return m
        case .rede(let m): return "Sem conexão com o servidor (\(m))."
        }
    }
}

final class APIClient {
    static let shared = APIClient()
    private init() {}

    /// Endereço padrão da API (Render em produção).
    /// Caso queira testar com back-end local no Mac via iPhone, altere para http://<IP_DO_MAC>:8080
    var baseURL = URL(string: "https://auditorio-inteligente.onrender.com")!
    var token: String?

    private let decoder = JSONDecoder()

    // MARK: - Chamadas

    func login(email: String, senha: String) async throws -> LoginResposta {
        let r: LoginResposta = try await enviar("POST", "/api/auth/login",
                                                corpo: ["email": email, "senha": senha], autenticado: false)
        token = r.token
        return r
    }

    func sessoesDoDia() async throws -> [SessaoPorta] {
        try await enviar("GET", "/api/assistente/sessoes")
    }

    /// Leitura do cartão (ou RA digitado).
    func registrarPresenca(sessaoId: Int64, ra: String, saida: Bool = false, cartao: Bool = true) async throws -> ResultadoPorta {
        try await enviar("POST", "/api/assistente/sessoes/\(sessaoId)/presencas",
                         corpo: ["ra": ra, "tipo": saida ? "SAIDA" : "ENTRADA", "metodo": cartao ? "CARTAO" : "MANUAL"])
    }

    /// Extra (depois do início, com vaga). nome só é exigido quando o RA não tem conta.
    func registrarExtra(sessaoId: Int64, ra: String, nome: String?) async throws -> ResultadoPorta {
        var corpo: [String: String] = ["ra": ra, "metodo": "CARTAO"]
        if let nome, !nome.isEmpty { corpo["nome"] = nome }
        return try await enviar("POST", "/api/assistente/sessoes/\(sessaoId)/extras", corpo: corpo)
    }

    /// Antes do início: inscreve na hora (confirmada ou fila).
    func inscreverNaPorta(sessaoId: Int64, ra: String) async throws -> ResultadoPorta {
        try await enviar("POST", "/api/assistente/sessoes/\(sessaoId)/inscricoes", corpo: ["ra": ra])
    }

    // MARK: - Base

    private func enviar<T: Decodable>(_ metodo: String, _ caminho: String,
                                      corpo: [String: String]? = nil,
                                      autenticado: Bool = true) async throws -> T {
        var req = URLRequest(url: baseURL.appendingPathComponent(caminho))
        req.httpMethod = metodo
        req.timeoutInterval = 60 // o Render grátis pode estar "acordando"
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        if let corpo {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try JSONSerialization.data(withJSONObject: corpo)
        }
        if autenticado, let token {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let (dados, resposta): (Data, URLResponse)
        do {
            (dados, resposta) = try await URLSession.shared.data(for: req)
        } catch {
            throw ApiErro.rede(error.localizedDescription)
        }
        let status = (resposta as? HTTPURLResponse)?.statusCode ?? 0
        if status == 401 { throw ApiErro.naoAutenticado }
        guard (200...299).contains(status) else {
            let msg = (try? decoder.decode(ErroApi.self, from: dados).mensagem) ?? "Erro \(status)"
            throw ApiErro.servidor(msg)
        }
        return try decoder.decode(T.self, from: dados)
    }
}
