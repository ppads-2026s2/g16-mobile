import Foundation
import CoreNFC
import Combine

final class NFCManager: NSObject, ObservableObject, NFCNDEFReaderSessionDelegate {
    @Published var scannedRA: String?
    @Published var scannedName: String?
    @Published var errorMessage: String?

    private var session: NFCNDEFReaderSession?
    var isSimulationEnabled = false

    func startScanning() {
        if isSimulationEnabled {
            // Simulação rápida de 0.5 s – RA e Nome
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.handleScannedRA("12345678", name: "Aluno Teste")
            }
            return
        }
        guard NFCNDEFReaderSession.readingAvailable else {
            errorMessage = "Este dispositivo não suporta NFC."
            return
        }
        session = NFCNDEFReaderSession(delegate: self, queue: nil, invalidateAfterFirstRead: true)
        session?.alertMessage = "Aproxime a etiqueta NFC do aluno."
        session?.begin()
    }

    private func handleScannedRA(_ ra: String, name: String) {
        // Limpar o RA deixando apenas dígitos
        let limpoRA = ra.filter { $0.isNumber }
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)

        guard limpoRA.count == 8 else {
            self.errorMessage = "RA inválido no cartão: deve conter 8 dígitos."
            return
        }

        self.scannedRA = limpoRA
        self.scannedName = trimmedName
        print("[NFC] RA \(limpoRA) e Nome \(trimmedName) lidos.")
    }

    // MARK: - NFCNDEFReaderSessionDelegate
    func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        DispatchQueue.main.async {
            // Não exibir erro se o usuário apenas cancelou a leitura
            if let nfcError = error as? NFCReaderError, nfcError.code == .readerSessionInvalidationErrorUserCanceled {
                self.session = nil
                return
            }
            self.errorMessage = error.localizedDescription
            self.session = nil
        }
    }

    func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
        guard let firstMessage = messages.first else {
            DispatchQueue.main.async {
                self.errorMessage = "Nenhuma mensagem NDEF encontrada."
            }
            return
        }

        var ra: String?
        var name: String?

        for record in firstMessage.records {
            if record.typeNameFormat == .nfcWellKnown,
               let typeString = String(data: record.type, encoding: .utf8),
               typeString == "T" {
                let payload = record.payload
                // Decodificação padrão NDEF Text Record:
                // O byte 0 contém o tamanho do código de idioma nos bits 0..5 (status & 0x3F)
                if !payload.isEmpty {
                    let status = payload[0]
                    let tamanhoIdioma = Int(status & 0x3F)
                    let headerOffset = 1 + tamanhoIdioma
                    if payload.count > headerOffset {
                        let textData = payload.subdata(in: headerOffset..<payload.count)
                        // A codificação pode ser UTF-8 ou UTF-16 (bit 7 do status), UTF-8 por padrão
                        let isUTF16 = (status & 0x80) != 0
                        let encoding: String.Encoding = isUTF16 ? .utf16 : .utf8
                        if let text = String(data: textData, encoding: encoding) {
                            if ra == nil {
                                ra = text
                            } else if name == nil {
                                name = text
                            }
                        }
                    }
                }
            }
        }

        DispatchQueue.main.async {
            if let ra = ra {
                self.handleScannedRA(ra, name: name ?? "")
                session.invalidate()
            } else {
                self.errorMessage = "Etiqueta NFC não contém registro de texto válido."
                session.invalidate()
            }
        }
    }
}
