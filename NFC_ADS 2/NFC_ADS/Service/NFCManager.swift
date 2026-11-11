//
//  NFCManager.swift
//  NFC_ADS
//
//  Created by André Contarelli Lima on 10/11/26.
//

import Foundation
import CoreNFC
import Combine

/// Classe responsável por iniciar a sessão NFC, ler a etiqueta e extrair o RA.
/// Inclui flag de simulação para desenvolvimento no simulador.
final class NFCManager: NSObject, ObservableObject, NFCNDEFReaderSessionDelegate {
    // MARK: - Public published properties
    @Published var scannedRA: String?
    @Published var errorMessage: String?
    
    // MARK: - Private
    private var session: NFCNDEFReaderSession?
    
    /// Quando true, a leitura NFC é simulada (útil para o simulador).
    var isSimulationEnabled = false
    
    // MARK: - Public API
    func startScanning() {
        if isSimulationEnabled {
            // Simulação rápida de 0.5 s
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.handleScannedRA("12345678")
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
    
    // MARK: - Private helpers
    private func handleScannedRA(_ ra: String) {
        let trimmed = ra.trimmingCharacters(in: .whitespacesAndNewlines)
        self.scannedRA = trimmed
        // Mock – troque por chamada real quando a API estiver pronta
        print("[Mock] RA \(trimmed) pronto para ser enviado.")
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
        // Procura por registro de texto (type "T") contendo o RA
        for record in firstMessage.records {
            if record.typeNameFormat == .nfcWellKnown,
               let typeString = String(data: record.type, encoding: .utf8),
               typeString == "T" { // Text record
                // O payload tem 3 bytes de cabeçalho (status + lang code)
                let payload = record.payload
                if payload.count > 3 {
                    let textData = payload.advanced(by: 3)
                    if let ra = String(data: textData, encoding: .utf8) {
                        DispatchQueue.main.async {
                            self.handleScannedRA(ra)
                        }
                        session.invalidate()
                        return
                    }
                }
            }
        }
        DispatchQueue.main.async {
            self.errorMessage = "Etiqueta NFC não contém um registro de texto válido."
        }
        session.invalidate()
    }
}
