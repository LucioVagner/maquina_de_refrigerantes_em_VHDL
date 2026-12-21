# Máquina de refrigerantes em VHDL

Trabalho Prático 1 de Circuitos Digitais II — Engenharia de Computação, UFPel.

## Funcionamento

O circuito estrutural controla estoque (0–15), fichas (0–5) e liberação de uma lata. Reset ativo-alto zera ambos os contadores. O clock de entrada de 27 MHz é dividido para 1 Hz; o genérico `HALF_PERIOD_CYCLES` permite acelerar a simulação, sem alterar o valor padrão na placa.

- `I_Mode = '0'`: venda. A cada borda de subida do clock dividido, `I_ticket = '0'` (botão ativo-baixo) incrementa uma ficha até cinco. Com cinco fichas e estoque disponível, a próxima borda zera as fichas, decrementa exatamente uma lata e ativa `O_Release` por um ciclo.
- `I_Mode = '1'`: abastecimento. Cada borda acrescenta `I_CanNumber` ao estoque até 15; a venda e a inserção de fichas ficam suspensas.
- Em falta de estoque, as cinco fichas permanecem acumuladas até reposição e retorno ao modo venda.

`O_Number` mostra estoque; `O_Value` mostra fichas; HEX0/HEX1 mostram unidade/dezena do estoque e HEX2 as fichas (decodificadores ativos-baixo). Os controles são amostrados por nível a 1 Hz, não por evento de botão; o circuito não implementa debounce.

## Arquitetura

`src/components/maq_refri.vhd` instancia divisor, lógica de controle, dois contadores, conversor BCD e três decodificadores. O pulso de liberação é registrado no mesmo clock dos contadores.

## Compilação e simulação

Com GHDL e GNU Make:

```sh
make test
```

O testbench `src/sim/maq_refri_tb.vhd` usa divisor acelerado e assertivas de reset, estoque vazio, limite de capacidade, bloqueio no abastecimento, venda consecutiva, pulso e displays. Forma de onda: `build/maq_refri_tb.ghw`.

Para FPGA DE-2 (Cyclone II), crie/abra o projeto Quartus II na pasta `src/components/` com a revisão `maq_refri`, usando o arquivo `maq_refri.qsf`, que lista todas as fontes e atribuições existentes. Verifique o reset, os pinos e o clock na placa antes de programá-la. A validação funcional não equivale a validação elétrica ou temporal.

## Autores

- Lúcio Vagner ([@LucioVagner](https://github.com/LucioVagner))
- Pedro

Projeto para fins acadêmicos na UFPel; uso livre para fins educacionais.
