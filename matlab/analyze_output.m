% analyze_output.m
% Legge l'uscita del filtro prodotta da Vivado (output_results_filtered.txt),
% la confronta col riferimento MATLAB e calcola il miglioramento di SNR.
% Eseguire PRIMA generate_signal.m, poi la simulazione in Vivado, poi questo.

clear; clc;
load('reference.mat');                  % clean, xq, NFIFO, Nb, fs
Nacc = Nb + round(log2(NFIFO));

% --- lettura uscita del filtro (stringhe binarie a Nacc bit, con segno) ---
lines = readlines('output_results_filtered.txt');
lines = lines(strlength(lines) > 0);
M = numel(lines);
y = zeros(M,1);
for k = 1:M
    v = bin2dec(char(lines(k)));
    if v >= 2^(Nacc-1), v = v - 2^Nacc; end     % complemento a 2 -> segno
    y(k) = v;
end

% --- riferimento: media mobile causale della sequenza quantizzata ---
xq   = double(xq(:));
yref = floor( filter(ones(1,NFIFO)/NFIFO, 1, xq) );   % il divide_by tronca

% allinea le lunghezze
L     = min([numel(y), numel(yref), numel(clean)]);
y     = y(1:L);   yref = yref(1:L);
clean = clean(1:L);   xin = xq(1:L);

% --- grafici ---
figure;
subplot(2,1,1);
plot(xin); hold on; plot(y,'LineWidth',1.5); grid on;
legend('ingresso rumoroso','uscita filtrata');
title(sprintf('Filtro a media mobile  (NFIFO = %d)', NFIFO));
subplot(2,1,2);
plot(clean,'k'); hold on; plot(y,'LineWidth',1.5); grid on;
legend('segnale pulito','uscita filtrata');
title('Confronto col segnale utile');

% --- SNR prima e dopo il filtro ---
snr_in  = 10*log10( sum(clean.^2) / sum((xin - clean).^2) );
snr_out = 10*log10( sum(clean.^2) / sum((y   - clean).^2) );
fprintf('SNR ingresso : %6.2f dB\n', snr_in);
fprintf('SNR uscita   : %6.2f dB   (NFIFO = %d)\n', snr_out, NFIFO);
fprintf('Miglioramento: %6.2f dB\n', snr_out - snr_in);

% Nota: ripetere con NFIFO = 32, 64, 128 e commentare come cresce l'SNR
% (finestra piu' lunga -> piu' rumore rimosso, ma piu' ritardo/smussamento).
