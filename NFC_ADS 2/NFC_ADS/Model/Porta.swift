import Foundation

struct LoginResposta: Decodable {
    let token: String
    let usuario: UsuarioResumo
}

struct UsuarioResumo: Decodable {
    let id: Int64
    let nome: String
    let papel: String
}

struct SessaoPorta: Decodable, Identifiable {
    var id: Int64 { sessaoId }
    let sessaoId: Int64
    let titulo: String
    let eventoTitulo: String
    let horaInicio: String
    let horaFim: String
    let espacoNome: String?
    let vagas: Int
    let vagasRestantes: Int64
    let presentes: Int64
    let situacao: String
    let portaAberta: Bool
}

struct ResultadoPorta: Decodable {
    let resultado: String
    let cor: String            // VERDE | AMARELO | VERMELHO
    let mensagem: String
    let inscricaoId: Int64?
    let nome: String?
    let ra: String?
    let ead: Bool
    let extra: Bool
    let posicaoFila: Int?
    let podeRegistrarExtra: Bool
    let podeInscrever: Bool
    let vagasRestantes: Int64
}

struct ErroApi: Decodable, Error {
    let status: Int
    let mensagem: String
}
