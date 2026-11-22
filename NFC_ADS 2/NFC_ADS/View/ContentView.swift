//
//  ContentView.swift
//  NFC_ADS
//
//  Fluxo integrado da portaria: Login -> Sessões de Hoje -> Leitura NFC
//

import SwiftUI

struct ContentView: View {
    @StateObject private var portaVM = PortaViewModel()

    var body: some View {
        Group {
            if portaVM.estaAutenticado {
                SessoesView(vm: portaVM)
            } else {
                LoginView(vm: portaVM)
            }
        }
    }
}

#Preview {
    ContentView()
}
