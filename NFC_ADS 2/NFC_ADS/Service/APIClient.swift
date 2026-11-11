import Foundation

final class APIClient {
    static let shared = APIClient()
    private init() {}
    
    /// Envia o RA para o backend (URL placeholder). Substitua pela URL real quando a API estiver pronta.
    func sendRA(_ ra: String) {
        guard let url = URL(string: "https://your-backend-onrender.com/api/presence") else {
            print("⚠️ URL inválida")
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let json = ["ra": ra]
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: json, options: [])
        } catch {
            print("⚠️ Erro ao serializar JSON: \(error)")
            return
        }
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ Erro de rede: \(error)")
                return
            }
            guard let http = response as? HTTPURLResponse else { return }
            if (200...299).contains(http.statusCode) {
                print("✅ RA \(ra) enviado com sucesso")
            } else {
                print("⚠️ Resposta inesperada: \(http.statusCode)")
            }
        }
        task.resume()
    }
}
