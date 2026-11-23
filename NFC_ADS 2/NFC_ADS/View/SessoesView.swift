import SwiftUI

struct SessoesView: View {
    @ObservedObject var vm: PortaViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Card de Identificação do Usuário Logado
                if let user = vm.usuarioLogado {
                    HStack(alignment: .center, spacing: 12) {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 36, height: 36)
                            .foregroundColor(.corMarca)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(user.nome)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.corTexto)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(user.papel)
                                .font(.system(size: 12, weight: .semibold))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(Color.corMarca.opacity(0.1))
                                .foregroundColor(.corMarca)
                                .cornerRadius(5)
                        }

                        Spacer()

                        Button(action: { vm.logout() }) {
                            HStack(spacing: 4) {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                Text("Sair")
                            }
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.corMarca)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.corErroFundo)
                            .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.corSuperficie)
                    .overlay(
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(Color.gray.opacity(0.15)),
                        alignment: .bottom
                    )
                }

                // Conteúdo da Lista de Sessões
                Group {
                    if vm.sessoes.isEmpty && !vm.carregando {
                        VStack(spacing: 16) {
                            Spacer()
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
                            Spacer()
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
            }
            .navigationTitle("Sessões de Hoje")
            .navigationBarTitleDisplayMode(.inline)
            .overlay {
                if vm.carregando && vm.sessoes.isEmpty {
                    ProgressView("Carregando sessões...")
                        .font(.ui(DesignTypography.textoSM))
                }
            }
        }
    }
}
