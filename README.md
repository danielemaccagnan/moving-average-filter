# Moving Average Filter - Informatica Industriale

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
docs/     relazione in 4 slide e grafici
data/     segnale di ingresso e uscite del filtro (32, 64, 128)
```

## Strumenti

- **Xilinx Vivado** (xsim) - simulazione
- **MATLAB** - generazione del segnale e analisi delle uscite

## Come rifare le prove

1. Con Vivado su Windows: doppio clic su `sim/run_vivado.bat`. Lancia i testbench
   dei moduli e il filtro con NFIFO = 32, 64 e 128, e scrive le uscite in `data/`.
   Se Vivado è in un'altra cartella, cambiare `VIVADO_BIN` all'inizio del file.
2. In MATLAB, dalla cartella `matlab/`: lanciare `analyze_output`.
   Controlla che l'uscita sia la media mobile esatta, calcola l'SNR e salva i grafici.

`data/mysignal.txt` è il segnale usato per i risultati. `generate_signal.m` ne crea
uno nuovo solo se il file non c'è: il rumore cambia, quindi vanno rifatte tutte le prove.

## Risultati

| NFIFO | guadagno sul seno | SNR ingresso | SNR uscita | miglioramento |
|-------|-------------------|--------------|------------|---------------|
| 32    | +0.45             | 3.03 dB      | 11.11 dB   | 8.1 dB        |
| 64    | -0.19             | 3.03 dB      | 7.53 dB    | 4.5 dB        |
| 128   | +0.12             | 3.01 dB      | 6.73 dB    | 3.7 dB        |

Uscite simulate con Vivado 2025.2 (xsim) e analizzate in MATLAB R2026b.
Il progetto è verificato in simulazione, non su scheda.

## Autore

Daniele Maccagnan - matricola 945269
