% generate_signal.m
% Genera un segnale di test (seno + rumore gaussiano), lo quantizza a Nb bit
% CON SEGNO e lo salva in mysignal.txt come stringhe binarie (complemento a 2),
% un campione per riga, MSB a sinistra. E' il formato letto da tb_filter_ma.vhd.

clear; clc;

Nb        = 8;        % bit per campione
NFIFO     = 64;       % finestra della media mobile (usa 32, 64, 128)
Nsamples  = 2048;     % numero di campioni
fs        = 1000;     % frequenza di campionamento [Hz]
f0        = 20;       % frequenza del segnale utile [Hz]
A         = 60;       % ampiezza del segnale (in livelli, < 127)
noise_std = 30;       % deviazione standard del rumore (in livelli)

n     = (0:Nsamples-1).';
clean = A*sin(2*pi*f0*n/fs);            % segnale utile
noise = noise_std*randn(Nsamples,1);    % rumore
x     = clean + noise;

% quantizzazione con segno: interi in [-2^(Nb-1), 2^(Nb-1)-1] con saturazione
qmax =  2^(Nb-1)-1;   %  +127
qmin = -2^(Nb-1);     %  -128
xq   = min(max(round(x), qmin), qmax);

% scrittura in complemento a 2 (Nb bit)
fid = fopen('mysignal.txt','w');
for k = 1:Nsamples
    v = xq(k);
    if v < 0, v = v + 2^Nb; end         % complemento a 2
    fprintf(fid, '%s\n', dec2bin(v, Nb));
end
fclose(fid);

save('reference.mat','clean','xq','NFIFO','Nb','fs');
fprintf('Scritti %d campioni in mysignal.txt (NFIFO = %d)\n', Nsamples, NFIFO);
