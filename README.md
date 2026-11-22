# Auditório Inteligente — App Portaria (NFC_ADS)

Aplicativo iOS em SwiftUI para controle de acesso e presença na portaria das sessões do **Auditório Inteligente** usando leitura de cartões NFC (NDEF) e integração em tempo real com a API do back-end.

## Funcionalidades
- **Autenticação:** Login com e-mail e senha para usuários com papel `ASSISTENTE` ou `ORGANIZADOR` com token Bearer JWT.
- **Sessões do Dia:** Lista as sessões do dia, indicando status da porta (aberta/fechada), ocupação de vagas e contagem de presentes com suporte a pull-to-refresh.
- **Leitura NFC Instantânea:** Leitura de etiquetas NFC NDEF contendo o RA do aluno (com fallback para digitação manual).
- **Feedback Visual por Cores:**
  - 🟢 **VERDE:** Presença registrada ou saída registrada.
  - 🟡 **AMARELO:** Presença já registrada anteriormente ou aluno em fila.
  - 🔴 **VERMELHO:** Aluno não inscrito, sala lotada, RA sem cadastro ou fora do horário.
- **Ações Contextuais de Portaria:**
  - Botão **"Registrar como extra"** (com campo para nome completo quando o RA não possui conta cadastrada).
  - Botão **"Inscrever agora"** diretamente pela porta.
- **Alternância Entrada / Saída:** Seletor segmentado para controle de fluxo de saída de alunos.

## Requisitos
- macOS com Xcode 15+
- iOS 16.0 ou superior
- iPhone compatível com leitura de tags NFC (iPhone 7 ou superior)

## Configuração do Endereço do Servidor (`baseURL`)
Em `Service/APIClient.swift`, o endereço é configurado automaticamente por ambiente:
- **Debug:** `http://localhost:8080` (ajuste para o IP local do Mac na rede ao rodar em dispositivo físico, ex: `http://192.168.0.10:8080`).
- **Release / Produção:** `https://auditorio-inteligente.onrender.com`.

## Testando sem Cartão NFC (Simulador)
No Xcode, edite o Scheme (`Product` > `Scheme` > `Edit Scheme...`), vá em **Run** > **Arguments** > **Environment Variables** e adicione:
- `SIMULATE_NFC = 1`

Ao clicar em **"Ler cartão NFC"**, o app simulará a leitura do RA de teste `12345678`.

## Contas de Teste
Apenas contas com papel **ASSISTENTE** ou **ORGANIZADOR** têm permissão de acesso à portaria:
- `henrique.storai@auditorio.local` (ORGANIZADOR)
- `pedro.kihara@auditorio.local` (ORGANIZADOR)
- `gabriel.athia@auditorio.local` (ORGANIZADOR)
- `andre.contarelli@auditorio.local` (ORGANIZADOR)
- `gabriel.gabriel@auditorio.local` (ORGANIZADOR)
- Senha inicial padrão: `Organizador@2026`
