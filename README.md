<div align="center">

# 🥤 Máquina de Refrigerantes em VHDL

<img src="https://img.shields.io/badge/VHDL-151515?style=for-the-badge&logo=microchip&logoColor=white" alt="VHDL"/>
<img src="https://img.shields.io/badge/Quartus_II-151515?style=for-the-badge&logo=intel&logoColor=0071C5" alt="Quartus II"/>
<img src="https://img.shields.io/badge/Altera_DE--2-151515?style=for-the-badge&logo=serverless&logoColor=white" alt="Altera DE-2"/>
<img src="https://img.shields.io/badge/UFPel-151515?style=for-the-badge&logo=linux&logoColor=white" alt="UFPel"/>

</div>

Projeto de um circuito digital que implementa o controle completo de uma máquina de venda de refrigerantes, desenvolvido como **Trabalho Prático 1** da disciplina de **Circuitos Digitais II**.

**Instituição:** Universidade Federal de Pelotas (UFPel) — Centro de Desenvolvimento Tecnológico  
**Curso:** Engenharia de Computação

---

## 📋 Descrição do Projeto

A máquina opera com dois modos distintos e exibe o estado atual em três displays de 7 segmentos da placa Altera DE-2:

| Modo | Entrada `I_Mode` | Comportamento |
|------|-----------------|---------------|
| **Venda** | `'0'` | O usuário insere fichas (`I_ticket`). Ao acumular **5 fichas**, o refrigerante é liberado automaticamente e o estoque é decrementado. |
| **Abastecimento** | `'1'` | O operador informa a quantidade de latas a adicionar (`I_CanNumber`). O estoque é atualizado com limite máximo de **15 unidades**. |

### Displays

| Display | Sinal | Exibe |
|---------|-------|-------|
| **HEX0** | Unidade do estoque | Ex: `5` (de `15`) |
| **HEX1** | Dezena do estoque  | Ex: `1` (de `15`) |
| **HEX2** | Fichas acumuladas  | 0 a 5 |

---

## 🏗️ Arquitetura

O projeto segue uma arquitetura **estrutural hierárquica**, onde `maq_refri` é o top-level que instancia e interliga todos os componentes:

```
maq_refri  (top-level)
├── Div_freq1Hz     — Divisor de frequência 27 MHz → 1 Hz
├── EdgeDetect      — Detector de borda para o pulso de venda
├── CtrlLogic       — Lógica de controle (fichas + estoque)
├── Contador (×2)   — Contador genérico com op: HOLD/LOAD/DEC/INC
├── Bin2BCD         — Conversor binário → BCD (dezena + unidade)
└── Dec7seg (×3)    — Decodificador BCD → 7 segmentos (ativo-baixo)
```

### Diagrama de Blocos

```
         clk (27MHz)
              │
        ┌─────▼──────┐
        │ Div_freq1Hz│──── clk_1Hz
        └────────────┘        │
                               ├──────────────────────────────┐
                               │                              │
                        ┌──────▼──────┐              ┌────────▼────────┐
              I_Mode ──▶│             │◀── fichas     │  Contador       │
           I_CanNumber ▶│  CtrlLogic  │               │  (cnt_fichas)   │◀── op_fichas
            I_ticket ──▶│             │──▶ op_fichas  └─────────────────┘
            I_release ──▶│             │──▶ op_estoque       │ fichas_4b
              estoque ──▶│             │──▶ load_val          │
                        │             │──▶ venda_ok ──▶ EdgeDetect ──▶ pulse_release
                        └─────────────┘
                              │ op_estoque / load_val
                        ┌─────▼───────────┐
                        │  Contador       │──▶ estoque_sig ──▶ Bin2BCD ──▶ Dec7seg (HEX0, HEX1)
                        │  (cnt_estoque)  │
                        └─────────────────┘
                                                               fichas_4b ──▶ Dec7seg (HEX2)
```

---

## 📁 Estrutura do Repositório

```
maquina_de_refrigerantes_em_VHDL/
├── README.md
├── .gitignore
└── src/
    ├── components/          # Todos os módulos VHDL sintetizáveis
    │   ├── maq_refri.vhd    # Top-level: instancia e interliga todos os blocos
    │   ├── maq_refri.qsf    # Projeto Quartus II (top-level)
    │   ├── CtrlLogic.vhd    # Lógica de controle (fichas + estoque)
    │   ├── ctrlLogic.qsf
    │   ├── Contador.vhd     # Contador genérico 4 bits (HOLD/LOAD/DEC/INC)
    │   ├── contador.qsf
    │   ├── Bin2BCD.vhd      # Conversor binário 4 bits → BCD (dezena + unidade)
    │   ├── Bin2BCD.qsf
    │   ├── Dec7seg.vhd      # Decodificador BCD → 7 segmentos (ativo-baixo)
    │   ├── dec7seg.qsf
    │   ├── div_freq1hz.vhd  # Divisor de frequência 27 MHz → 1 Hz
    │   └── div_freq1hz.qsf
    └── sim/
        └── maq_refri_tb.vhd # Testbench do top-level
```

---

## 🔩 Componentes

### `maq_refri` — Top-Level

Entidade principal. Integra todos os blocos e mapeia os sinais internos.

| Port | Dir | Tipo | Descrição |
|------|-----|------|-----------|
| `clk` | in | `std_logic` | Clock do sistema (27 MHz — DE-2) |
| `rst` | in | `std_logic` | Reset assíncrono ativo-alto |
| `I_Mode` | in | `std_logic` | `'0'` = Venda, `'1'` = Abastecimento |
| `I_CanNumber` | in | `std_logic_vector(3:0)` | Quantidade de latas a abastecer |
| `I_ticket` | in | `std_logic` | Inserção de ficha (ativo-baixo, KEY da DE-2) |
| `O_Number` | out | `std_logic_vector(3:0)` | Estoque atual |
| `O_Value` | out | `std_logic_vector(2:0)` | Fichas acumuladas |
| `O_Release` | out | `std_logic` | Pulso de liberação do refrigerante |
| `HEX0` | out | `std_logic_vector(6:0)` | Display — unidade do estoque |
| `HEX1` | out | `std_logic_vector(6:0)` | Display — dezena do estoque |
| `HEX2` | out | `std_logic_vector(6:0)` | Display — fichas acumuladas |

---

### `CtrlLogic` — Lógica de Controle

Bloco combinacional que decide as operações dos contadores a cada ciclo.

**Lógica das fichas:**
- `I_release = '1'` → Zera fichas (`op = LOAD 0`) — prioridade máxima
- `I_ticket = '0'` e `fichas < 5` → Incrementa fichas
- Caso contrário → Mantém

**Lógica do estoque:**
- `I_Mode = '1'` → Carrega `estoque + I_CanNumber` (limitado a 15)
- `I_release = '1'` → Decrementa estoque
- Caso contrário → Mantém

---

### `Contador` — Contador Genérico 4 bits

Registrador com quatro operações selecionadas pelo vetor `op`:

| `op` | Operação |
|------|----------|
| `"00"` | **HOLD** — mantém o valor |
| `"01"` | **LOAD** — carrega a entrada `a` |
| `"10"` | **DEC** — decrementa (`cnt - 1`) |
| `"11"` | **INC** — incrementa (`cnt + 1`) |

---

### `Div_freq1Hz` — Divisor de Frequência

Divide o clock de **27 MHz** da placa DE-2 por 27.000.000, gerando um clock de **1 Hz**. Usa um contador de 25 bits que togla a saída ao atingir 13.499.999 (`0xCDFE5F`).

---

### `Bin2BCD` — Conversor Binário para BCD

Converte um valor binário de 4 bits (0–15) em dois dígitos BCD separados (dezena e unidade), para alimentar os displays de 7 segmentos.

---

### `Dec7seg` — Decodificador 7 Segmentos

Decodificador BCD → 7 segmentos com saída **ativo-baixo**, compatível com os displays HEX do kit Altera DE-2.

```
  aaa
 f   b
 f   b
  ggg
 e   c
 e   c
  ddd
```

---

## 🚀 Como Usar no Quartus II

1. **Abra o Quartus II** e carregue o projeto `maq_refri.qsf` em `src/components/`.
2. Compile o projeto (**Processing → Start Compilation**).
3. Faça o **Pin Assignment** conforme a placa Altera DE-2:
   - `clk` → `PIN_N2` (27 MHz)
   - `rst` → `PIN_G26` (KEY[0])
   - `I_ticket` → `PIN_N23` (KEY[1])
   - `I_Mode` → `PIN_AB28` (SW[0])
   - `I_CanNumber` → SW[4..1]
   - `HEX0..HEX2` → conectores HEX0..HEX2 da placa
4. Programe a FPGA (**Tools → Programmer**).

---

## 🧪 Simulação (Testbench)

O testbench `src/sim/maq_refri_tb.vhd` executa o seguinte roteiro:

1. **Reset** por 100 ns
2. **Abastecimento** de 5 latas (`I_Mode='1'`, `I_CanNumber="0101"`)
3. **Inserção de fichas**: mantém `I_ticket='1'` por 300 ns (simulando pressionar o botão)
4. Verifica liberação do refrigerante e decremento do estoque

> **Nota:** O clock do testbench usa período de 20 ns (50 MHz). Como o divisor de frequência é projetado para 27 MHz, ajuste a constante `T` ou substitua o `Div_freq1Hz` por um divisor menor para simulação.

---

## 👥 Autores

| Nome | GitHub |
|------|--------|
| Lúcio Vagner | [@LucioVagner](https://github.com/LucioVagner) |
| Pedro | — |

---

## 📄 Licença

Este projeto foi desenvolvido para fins acadêmicos na UFPel. Uso livre para fins educacionais.
