import SwiftUI

struct LoginView: View {
    @ObservedObject var vm: PortaViewModel
    @State private var email = ""
    @State private var senha = ""

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            VStack(spacing: 8) {
                Image(systemName: "person.badge.shield.checkmark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .foregroundColor(.corMarca)

                Text("Acesso da Portaria")
                    .font(.titulo(DesignTypography.tituloMD))
                    .foregroundColor(.corMarca)

                Text("Entre com sua conta de monitor ou organizador")
                    .font(.ui(DesignTypography.textoSM))
                    .foregroundColor(.corTextoSec)
                    .multilineTextAlignment(.center)
            }

            VStack(spacing: 16) {
                TextField("E-mail", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .padding()
                    .background(Color.corSuperficie)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )

                SecureField("Senha", text: $senha)
                    .padding()
                    .background(Color.corSuperficie)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )

                if let erro = vm.erro {
                    Text(erro)
                        .font(.ui(DesignTypography.textoSM))
                        .foregroundColor(.corErro)
                        .multilineTextAlignment(.center)
                }

                if vm.carregando {
                    VStack(spacing: 8) {
                        ProgressView()
                        Text("Conectando ao servidor… (pode levar até 60s)")
                            .font(.ui(DesignTypography.textoXS))
                            .foregroundColor(.corTextoSec)
                    }
                    .padding(.top, 4)
                }

                Button(action: {
                    Task {
                        await vm.login(email: email, senha: senha)
                    }
                }) {
                    Text(vm.carregando ? "Entrando..." : "Entrar")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(BrandButtonStyle())
                .disabled(email.isEmpty || senha.isEmpty || vm.carregando)
            }
            .padding(.horizontal)

            Spacer()
        }
        .padding()
        .background(Color.corFundo.ignoresSafeArea())
    }
}
