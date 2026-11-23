import SwiftUI

struct SessoesView: View {
    @ObservedObject var vm: PortaViewModel

    var body: some View {
        NavigationStack {
            Group {
                if vm.sessoes.isEmpty && !vm.carregando {
                    VStack(spacing: 16) {
                        Image(systemName: "calendar.badge.exclamationmark")
                            .font(.system(size: 48))
                            .foregroundColor(.corTextoSec)

                        Text("Nenhuma sessão encontrada para hoje.")
                            .font(.ui(DesignTypography.textoMD))
                            .foregroundColor(.corTextoSec)

                        Button("Atualizar") {
                            Task { await vm.carregarSessoes() }
                        }
                        .buttonStyle(BrandButtonStyle())
                    }
                    .padding()
                } else {
                    List(vm.sessoes) { sessao in
                        NavigationLink(destination: LeituraView(vm: vm).onAppear {
                            vm.sessaoAtual = sessao
                            vm.ultimo = nil
                            vm.ultimoRA = nil
                            vm.erro = nil
                        }) {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(sessao.titulo)
                                        .font(.ui(DesignTypography.tituloXS))
                                        .foregroundColor(.corTexto)
                                    Spacer()
                                    if !sessao.portaAberta {
                                        Text("Fechada")
                                            .font(.ui(DesignTypography.textoXS))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.corErroFundo)
                                            .foregroundColor(.corErro)
                                            .cornerRadius(4)
                                    } else {
                                        Text("Aberta")
                                            .font(.ui(DesignTypography.textoXS))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.corSucessoFundo)
                                            .foregroundColor(.corSucesso)
                                            .cornerRadius(4)
                                    }
                                }

                                Text(sessao.eventoTitulo)
                                    .font(.ui(DesignTypography.textoSM))
                                    .foregroundColor(.corTextoSec)

                                HStack {
                                    Label("\(sessao.horaInicio) - \(sessao.horaFim)", systemImage: "clock")
                                    if let espaco = sessao.espacoNome {
                                        Label(espaco, systemImage: "mappin.and.ellipse")
                                    }
                                }
                                .font(.ui(DesignTypography.textoXS))
                                .foregroundColor(.corTextoSec)

                                HStack(spacing: 16) {
                                    Text("Presentes: \(sessao.presentes)")
                                        .font(.ui(DesignTypography.textoXS))
                                        .bold()
                                    Text("Vagas restantes: \(sessao.vagasRestantes)")
                                        .font(.ui(DesignTypography.textoXS))
                                        .foregroundColor(sessao.vagasRestantes > 0 ? .corSucesso : .corErro)
                                }
                                .padding(.top, 2)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .refreshable {
                        await vm.carregarSessoes()
                    }
                }
            }
            .navigationTitle("Sessões de Hoje")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if let user = vm.usuarioLogado {
                        HStack(spacing: 8) {
                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.corMarca)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(user.nome)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.corTexto)
                                Text(user.papel)
                                    .font(.system(size: 11))
                                    .foregroundColor(.corTextoSec)
                            }
                        }
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Sair") {
                        vm.logout()
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.corMarca)
                }
            }
            .overlay {
                if vm.carregando && vm.sessoes.isEmpty {
                    ProgressView("Carregando sessões...")
                        .font(.ui(DesignTypography.textoSM))
                }
            }
        }
    }
}
