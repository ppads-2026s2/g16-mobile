//
//  NFCViewModel.swift
//  NFC_ADS
//
//  View‑Model (MVVM) que conecta a UI ao NFCManager.
//

import Foundation
import Combine

final class NFCViewModel: NSObject, ObservableObject {
    // Dados do aluno que foram lidos
    @Published var student: Student?
    // Mensagem de erro (ex.: NFC não suportado ou falha de leitura)
    @Published var errorMessage: String?
    // Estado da sessão de leitura
    @Published var isScanning = false

    // Instância única do manager NFC
    let nfcManager = NFCManager()
    private var cancellables = Set<AnyCancellable>()

    override init() {
        super.init()
        // Quando o manager emite um RA, criamos/atualizamos o Student
        nfcManager.$scannedRA
            .compactMap { $0 }
            .sink { [weak self] ra in
                self?.student = Student(name: "", ra: ra)
                self?.isScanning = false
            }
            .store(in: &cancellables)
        // Propaga erros do manager
        nfcManager.$errorMessage
            .compactMap { $0 }
            .sink { [weak self] err in
                self?.errorMessage = err
                self?.isScanning = false
            }
            .store(in: &cancellables)
    }

    /// Inicia a leitura NFC.
    func startScan() {
        #if DEBUG
        // Habilita a simulação se a variável de ambiente estiver definida
        if ProcessInfo.processInfo.environment["SIMULATE_NFC"] == "1" {
            nfcManager.isSimulationEnabled = true
        }
        #endif
        // Reset UI
        self.errorMessage = nil
        self.student = nil
        self.isScanning = true
        nfcManager.startScanning()
    }
}
