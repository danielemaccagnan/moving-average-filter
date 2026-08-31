# Moving Average Filter — Informatica Industriale

Progetto del corso di **Informatica Industriale** (FPGA Design), Università degli
Studi di Milano-Bicocca.

Filtro a **media mobile** (Moving Average) implementato in **VHDL** per FPGA e
verificato in **Vivado**, con generazione e analisi del segnale in **MATLAB**.

## Descrizione

Il filtro calcola la media mobile causale su una finestra di `NFIFO` campioni:

```
y[n] = ( x[n] + x[n-1] + ... + x[n-NFIFO+1] ) / NFIFO
```

realizzata in modo efficiente con l'aggiornamento ricorsivo della somma
(così ogni campione costa una sola somma e una sola sottrazione):

```
S[n] = S[n-1] + x[n] - x[n-NFIFO]     (somma corrente)
y[n] = S[n] / NFIFO                    (media)
```

Il modulo top-level `filter_ma` è composto da quattro sotto-moduli:

| modulo        | funzione                                                        |
|---------------|-----------------------------------------------------------------|
| `fifo`        | registro a scorrimento di NFIFO celle (gli ultimi NFIFO campioni)|
| `multiadder`  | sommatore a 3 ingressi: `x[n] - x[n-NFIFO] + S[n-1]`            |
| `accumulator` | registro che mantiene la somma corrente `S[n]`                  |
| `divide_by`   | divisione per NFIFO = 2^log2NFIFO (shift a destra)              |

## Struttura del repository

```
src/      sorgenti VHDL del design
sim/      testbench VHDL
matlab/   script MATLAB (generazione segnale + rumore, confronto uscite)
docs/     specifica e appunti
data/     file dei segnali (generati, NON versionati)
```

## Strumenti

- **Xilinx Vivado** — simulazione e sintesi
- **MATLAB** — generazione del segnale con rumore e confronto delle uscite

## Avanzamento

- [x] Struttura del progetto
- [x] Modulo `divide_by`
- [ ] Modulo `accumulator`
- [ ] Modulo `fifo`
- [ ] Modulo `multiadder`
- [ ] Top-level `filter_ma`
- [ ] Testbench
- [ ] Verifica a NFIFO = 32, 64, 128
- [ ] Analisi SNR in MATLAB

## Autore

Daniele — matricola 945269
