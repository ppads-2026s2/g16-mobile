import SwiftUI

struct LeituraView: View {
    @ObservedObject var vm: PortaViewModel
    @State private var nomeExtra = ""
    @State private var raDigitado = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Cabeçalho da Sessão
                if let sessao = vm.sessaoAtual {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(sessao.titulo)
                            .font(.titulo(DesignTypography.tituloXS))
                            .foregroundColor(.corTexto)
                        
                        Text(sessao.eventoTitulo)
                            .font(.ui(DesignTypography.textoMD))
                            .foregroundColor(.corTextoSec)

                        HStack {
                            Label("\(sessao.horaInicio) - \(sessao.horaFim)", systemImage: "clock")
                            if let espaco = sessao.espacoNome {
                                Label(espaco, systemImage: "mappin.and.ellipse")
                            }
                        }
                        .font(.ui(DesignTypography.textoSM))
                        .foregroundColor(.corTextoSec)

                        HStack(spacing: 16) {
                            Text("Presentes: \(sessao.presentes)")
                                .font(.ui(DesignTypography.textoSM))
                                .bold()
                            Text("Vagas restantes: \(sessao.vagasRestantes)")
                                .font(.ui(DesignTypography.textoSM))
                                .foregroundColor(sessao.vagasRestantes > 0 ? .corSucesso : .corErro)
                        }
                        .padding(.top, 4)

                        if !sessao.portaAberta {
                            Text("⚠️ Porta fechada (abre 30 min antes do início)")
                                .font(.ui(DesignTypography.textoXS))
                                .foregroundColor(.corEspera)
                                .padding(.top, 2)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.corSuperficie)
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
                }

                // Seletor de Modo: Registrar Entrada vs Registrar Saída
                VStack(alignment: .leading, spacing: 6) {
                    Text("Operação a registrar no cartão/RA:")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.corTextoSec)

                    Picker("Tipo de Acesso", selection: $vm.modoSaida) {
                        Text("Registrar Entrada").tag(false)
                        Text("Registrar Saída").tag(true)
                    }
                    .pickerStyle(.segmented)
                }

                // Feedback da Última Leitura
                if let r = vm.ultimo {
                    VStack(spacing: 10) {
                        Text(r.mensagem)
                            .font(.ui(DesignTypography.tituloXS))
                            .bold()
                            .multilineTextAlignment(.center)

                        if let nome = r.nome {
                            Text(nome)
                                .font(.ui(DesignTypography.tituloSM))
                                .bold()
                        }

                        if let ra = r.ra {
                            Text("RA: \(ra)")
                                .font(.ui(DesignTypography.textoMD))
                        }

                        if r.ead {
                            Text("Aluno EaD")
                                .font(.ui(DesignTypography.textoXS))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.white.opacity(0.2))
                                .cornerRadius(6)
                        }

                        if let fila = r.posicaoFila {
                            Text("Posição na fila: \(fila)")
                                .font(.ui(DesignTypography.textoSM))
                                .bold()
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 140)
                    .padding()
                    .background(cor(r.cor))
                    .foregroundColor(.white)
                    .cornerRadius(16)
                    .shadow(color: cor(r.cor).opacity(0.3), radius: 8, x: 0, y: 4)

                    // Ação: Registrar como Extra
                    if r.podeRegistrarExtra {
                        VStack(spacing: 8) {
                            if r.resultado == "RA_NAO_CADASTRADO" {
                                TextField("Nome completo do aluno", text: $nomeExtra)
                                    .textFieldStyle(.roundedBorder)
                                    .font(.ui(DesignTypography.textoMD))
                            }
                            Button("Registrar como extra") {
                                Task {
                                    await vm.registrarExtra(nome: nomeExtra.isEmpty ? nil : nomeExtra)
                                    nomeExtra = ""
                                }
                            }
                            .buttonStyle(BrandButtonStyle())
                        }
                        .padding()
                        .background(Color.corSuperficie)
                        .cornerRadius(12)
                    }

                    // Ação: Inscrever Agora
                    if r.podeInscrever {
                        Button("Inscrever agora") {
                            Task { await vm.inscreverAgora() }
                        }
                        .buttonStyle(BrandButtonStyle())
                    }
                }

                // Mensagem de Erro
                if let erro = vm.erro {
                    Text(erro)
                        .font(.ui(DesignTypography.textoSM))
                        .foregroundColor(.corErro)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                if vm.carregando {
                    ProgressView("Processando...")
                        .font(.ui(DesignTypography.textoSM))
                        .foregroundColor(.corTextoSec)
                }

                // Botão de Leitura NFC
                Button(action: { vm.nfc.startScan() }) {
                    HStack {
                        Image(systemName: "antenna.radiowaves.left.and.right")
                        Text(vm.nfc.isScanning ? "Aproxime o cartão..." : "Ler cartão NFC")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(BrandButtonStyle())
                .disabled(vm.carregando || vm.nfc.isScanning)

                // Leitura Manual (Digitar RA)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Leitura manual:")
                        .font(.ui(DesignTypography.textoSM))
                        .foregroundColor(.corTextoSec)

                    HStack {
                        TextField("Digite o RA (8 dígitos)", text: $raDigitado)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                            .font(.ui(DesignTypography.textoMD))

                        Button("Enviar") {
                            let ra = raDigitado
                            raDigitado = ""
                            Task {
                                await vm.ler(ra: ra, cartao: false)
                            }
                        }
                        .buttonStyle(BrandButtonStyle())
                        .disabled(raDigitado.count != 8 || vm.carregando)
                    }
                }
                .padding()
                .background(Color.corSuperficie)
                .cornerRadius(12)
            }
            .padding()
        }
        .background(Color.corFundo.ignoresSafeArea())
        .navigationTitle("Controle de Portaria")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func cor(_ nome: String) -> Color {
        switch nome {
        case "VERDE": return Color.corSucesso
        case "AMARELO": return Color.corEspera
        default: return Color.corErro
        }
    }
}
