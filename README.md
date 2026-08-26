# ⛽ AutoControl — Gestão de Abastecimento

O **AutoControl** é uma aplicação mobile criada para auxiliar motoristas no acompanhamento de despesas com combustível. O sistema mantém o histórico de abastecimentos, calcula o preço médio por litro pago e descobre a média de consumo do veículo em km/L comparando as edições consecutivas de quilometragem.

---

## 📷 Screenshots

| Tela Splash | Histórico de Abastecimento | Novo Abastecimento |
| :---: | :---: | :---: |
| <img src="flutter_consumo_de_agua/assets/1.png" width="220" alt="Tela Splash"/> | <img src="flutter_consumo_de_agua/assets/2.png" width="220" alt="Tela Home"/> | <img src="flutter_consumo_de_agua/assets/3.png" width="220" alt="Modal de Registro"/> |

---

##  Funcionalidades

- **Cálculo do Consumo Médio (km/L):** Comparativo automático entre o abastecimento atual e o anterior com base na quilometragem percorrida.
- **Média Geral de Custos:** Exibição do valor médio por litro gasto em todos os abastecimentos efetuados.
- **Múltiplos Combustíveis:** Suporte para Gasolina, Etanol, Diesel e GNV.
- **Ordenação Automática:** Exibição dos abastecimentos mais recentes no topo.

---

##  Tecnologias Utilizadas

- **Flutter** (Dart)

---

##  Estrutura do Projeto

desafio/abastecimento/
├── assets/
│   └── gasolina.png
├── lib/
│   ├── abastecimento.dart
│   ├── home_screen.dart
│   ├── main.dart
│   └── splash_screen.dart
└── pubspec.yaml


---

##  Como Executar

1. Clone o repositório:
   ```bash
   git clone [https://github.com/seu-usuario/desafio.git](https://github.com/seu-usuario/desafio.git)
Acesse a pasta do projeto:

Bash
cd desafio/abastecimento
Instale as dependências:

Bash
flutter pub get
Execute a aplicação:

Bash
flutter run
