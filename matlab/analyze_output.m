% analyze_output.m
load('reference.mat');
Nacc = Nb + round(log2(NFIFO));

lines = readlines('output_results_filtered.txt');
lines = lines(strlength(lines) > 0);
M = numel(lines);
y = zeros(M,1);
for k = 1:M
    v = bin2dec(char(lines(k)));
    if v >= 2^(Nacc-1), v = v - 2^Nacc; end
    y(k) = v;
end

xq  = double(xq(:));
L0  = min([numel(y), numel(xq), numel(clean)]);
y = y(1:L0); xin = xq(1:L0); clean = clean(1:L0);

% --- ritardo ottimo trovato per correlazione ---
maxlag = NFIFO;
c = zeros(maxlag+1,1);
for dd = 0:maxlag
    a = y(dd+1:end); b = clean(1:numel(a));
    c(dd+1) = (a'*b)^2 / (a'*a);
end
[~,imax] = max(c);
d = imax-1;
fprintf('ritardo stimato d = %d campioni\n', d);

yshift = y(d+1:end);
cl     = clean(1:numel(yshift));
xi     = xin(1:numel(yshift));

g  = (yshift'*cl) / (yshift'*yshift);
ys = g * yshift;

figure;
subplot(2,1,1); plot(xi); hold on; plot(ys,'LineWidth',1.5); grid on;
legend('ingresso rumoroso','uscita filtrata (riscalata)');
title(sprintf('Media mobile NFIFO=%d',NFIFO));
subplot(2,1,2); plot(cl,'k','LineWidth',1); hold on; plot(ys,'LineWidth',1.5); grid on;
legend('segnale pulito','uscita filtrata (allineata)'); title('Confronto col segnale utile');

snr_in  = 10*log10( sum(cl.^2) / sum((xi - cl).^2) );
snr_out = 10*log10( sum(cl.^2) / sum((ys - cl).^2) );
fprintf('SNR ingresso : %6.2f dB\n', snr_in);
fprintf('SNR uscita   : %6.2f dB  (NFIFO=%d)\n', snr_out, NFIFO);
fprintf('Miglioramento: %6.2f dB\n', snr_out - snr_in);