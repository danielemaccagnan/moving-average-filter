# Specifica del progetto

## Obiettivo
Progettare in VHDL il filtro a media mobile `filter_ma` e verificarlo in Vivado,
confrontando l'uscita con il riferimento MATLAB.

## Parametri
- `Nb` = 8 bit per campione
- `NFIFO` = numero di campioni della finestra (potenza di 2)
- `log2NFIFO` = numero di bit di shift per la divisione
- Accumulatore su `Nb + log2NFIFO` bit (per non avere overflow nella somma)

## Architettura
```
x[n] --> [ fifo ] --> x[n-NFIFO]
   \                        |
    \--> [ multiadder: x[n] - x[n-NFIFO] + S[n-1] ] --> [ accumulator ] --> S[n]
                                                                |
                                                          [ divide_by ] --> y[n]
```

## Cosa chiede il tema (da completare)
1. Progettare i 4 moduli (`fifo`, `multiadder`, `accumulator`, `divide_by`)
   ciascuno con il proprio testbench.
2. Progettare il top-level `filter_ma`.
3. Verificare `filter_ma` con **NFIFO = 32, 64 e 128**.
4. Visualizzare le uscite in MATLAB e commentare come cambia l'SNR al variare di NFIFO.

## Flusso MATLAB
1. Genera il segnale con rumore e lo quantizza (`mysignal.txt`).
2. Vivado legge `mysignal.txt`, filtra, scrive `output_results_filtered.txt`.
3. MATLAB rilegge l'uscita e la confronta con `movmean`.
