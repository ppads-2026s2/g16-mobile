//
//  ContentView.swift
//  NFC_ADS
//
//  Updated to use MVVM and Design System.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = NFCViewModel()
    
    var body: some View {
        VStack(spacing: 24) {
            // Título usando a tipografia do design system
            Text("Leitura de NFC")
                .font(.titulo(DesignTypography.tituloLG))
                .foregroundColor(.corMarca)
                .padding(.top, 8)
            
            // Exibe o aluno quando houver RA lido
            if let student = viewModel.student {
                VStack(alignment: .leading, spacing: 4) {
                    Text("RA: \(student.ra)")
                        .font(.ui(DesignTypography.tituloMD))
                        .foregroundColor(.corTexto)
                    if !student.name.isEmpty {
                        Text("Nome: \(student.name)")
                            .font(.ui(DesignTypography.textoMD))
                    }
                }
                .padding()
                .background(Color.corSuperficie)
                .cornerRadius(8)
                .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
            }
            
            // Mensagem de erro
            if let err = viewModel.errorMessage {
                Text(err)
                    .font(.ui(DesignTypography.textoSM))
                    .foregroundColor(.corErro)
            }
            
            // Botão de escaneamento
            Button(action: { viewModel.startScan() }) {
                HStack {
                    Image(systemName: "antenna.radiowaves.left.and.right")
                    Text(viewModel.isScanning ? "Escaneando…" : "Escanear etiqueta")
                }
            }
            .buttonStyle(BrandButtonStyle())
            .disabled(viewModel.isScanning)
        }
        .padding(.horizontal, 24)
        .onAppear {
            // Habilita simulação quando a variável de ambiente está setada
//            #if DEBUG
//            if ProcessInfo.processInfo.environment["SIMULATE_NFC"] == "1" {
//                viewModel.nfcManager.isSimulationEnabled = true
//            }
//            #endif
        }
    }
}

#Preview {
    ContentView()
}
