//
//  NFCViewModel.swift
//  NFC_ADS
//
//  Updated to handle both RA and Name from NFC tag.
//

import Foundation
import Combine

final class NFCViewModel: NSObject, ObservableObject {
    // Dados do aluno lidos da tag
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
        // Combina RA e Nome emitidos pelo NFCManager
        nfcManager.$scannedRA
            .combineLatest(nfcManager.$scannedName)
            .compactMap { ra, name -> Student? in
                guard let ra = ra else { return nil }
                return Student(name: name ?? "", ra: ra)
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] student in
                self?.student = student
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
