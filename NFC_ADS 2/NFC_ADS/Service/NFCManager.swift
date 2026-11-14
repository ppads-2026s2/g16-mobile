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
            // Simulação rápida de 0.5 s – RA e Nome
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
        let trimmedRA = ra.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.scannedRA = trimmedRA
        self.scannedName = trimmedName
        // Mock – troque por chamada real quando a API estiver pronta
        print("[Mock] RA \(trimmedRA) e Nome \(trimmedName) prontos para ser enviados.")
    }

    // MARK: - NFCNDEFReaderSessionDelegate
    func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        DispatchQueue.main.async {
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
                if payload.count > 3 {
                    let textData = payload.advanced(by: 3)
                    if let text = String(data: textData, encoding: .utf8) {
                        if ra == nil {
                            ra = text
                        } else if name == nil {
                            name = text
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
