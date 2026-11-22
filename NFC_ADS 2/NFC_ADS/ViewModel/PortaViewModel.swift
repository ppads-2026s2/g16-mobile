import Foundation
import Combine

@MainActor
final class PortaViewModel: ObservableObject {
    @Published var sessoes: [SessaoPorta] = []
    @Published var sessaoAtual: SessaoPorta?
    @Published var ultimo: ResultadoPorta?
    @Published var ultimoRA: String?
    @Published var erro: String?
    @Published var carregando = false
    @Published var modoSaida = false

    // Estado de autenticação
    @Published var usuarioLogado: UsuarioResumo?
    @Published var estaAutenticado = false

    let nfc = NFCViewModel()
    private var cancellables = Set<AnyCancellable>()

    init() {
        // Cada cartão lido vira uma chamada à API.
        nfc.$student
            .compactMap { $0 }
            .sink { [weak self] aluno in
                Task { await self?.ler(ra: aluno.ra, cartao: true) }
            }
            .store(in: &cancellables)

        // Propaga erros de NFC para a UI
        nfc.$errorMessage
            .compactMap { $0 }
            .sink { [weak self] msg in
                self?.erro = msg
            }
            .store(in: &cancellables)
    }

    func login(email: String, senha: String) async {
        carregando = true
        erro = nil
        defer { carregando = false }
        do {
            let resposta = try await APIClient.shared.login(email: email, senha: senha)
            usuarioLogado = resposta.usuario
            estaAutenticado = true
            await carregarSessoes()
        } catch {
            erro = error.localizedDescription
        }
    }

    func logout() {
        APIClient.shared.token = nil
        usuarioLogado = nil
        estaAutenticado = false
        sessoes = []
        sessaoAtual = nil
        ultimo = nil
        ultimoRA = nil
        erro = nil
    }

    func carregarSessoes() async {
        carregando = true
        erro = nil
        defer { carregando = false }
        do {
            sessoes = try await APIClient.shared.sessoesDoDia()
        } catch {
            if case ApiErro.naoAutenticado = error {
                logout()
            }
            erro = error.localizedDescription
        }
    }

    func ler(ra: String, cartao: Bool) async {
        guard let sessao = sessaoAtual else { return }
        let raLimpo = ra.filter { $0.isNumber }
        guard raLimpo.count == 8 else {
            erro = "RA deve conter 8 dígitos."
            return
        }
        ultimoRA = raLimpo
        carregando = true
        erro = nil
        defer { carregando = false }
        do {
            ultimo = try await APIClient.shared.registrarPresenca(sessaoId: sessao.sessaoId, ra: raLimpo,
                                                                 saida: modoSaida, cartao: cartao)
            await atualizarSessaoAtual()
        } catch {
            if case ApiErro.naoAutenticado = error {
                logout()
            }
            erro = error.localizedDescription
        }
    }

    func registrarExtra(nome: String?) async {
        guard let sessao = sessaoAtual, let ra = ultimoRA else { return }
        carregando = true
        erro = nil
        defer { carregando = false }
        do {
            ultimo = try await APIClient.shared.registrarExtra(sessaoId: sessao.sessaoId, ra: ra, nome: nome)
            await atualizarSessaoAtual()
        } catch {
            if case ApiErro.naoAutenticado = error {
                logout()
            }
            erro = error.localizedDescription
        }
    }

    func inscreverAgora() async {
        guard let sessao = sessaoAtual, let ra = ultimoRA else { return }
        carregando = true
        erro = nil
        defer { carregando = false }
        do {
            ultimo = try await APIClient.shared.inscreverNaPorta(sessaoId: sessao.sessaoId, ra: ra)
            await atualizarSessaoAtual()
        } catch {
            if case ApiErro.naoAutenticado = error {
                logout()
            }
            erro = error.localizedDescription
        }
    }

    private func atualizarSessaoAtual() async {
        guard let atual = sessaoAtual else { return }
        if let lista = try? await APIClient.shared.sessoesDoDia() {
            sessoes = lista
            sessaoAtual = lista.first { $0.sessaoId == atual.sessaoId } ?? atual
        }
    }
}
