% generate_signal.m
rng(0);               % fissa il rumore: stesso segnale nei tre casi
Nb        = 8;
NFIFO     = 128;       % <-- questo lo cambierai: 32, poi 64, poi 128
Nsamples  = 2048;
fs        = 1000;
f0        = 20;
A         = 60;
noise_std = 30;

n     = (0:Nsamples-1).';
clean = A*sin(2*pi*f0*n/fs);
noise = noise_std*randn(Nsamples,1);
x     = clean + noise;

qmax =  2^(Nb-1)-1;
qmin = -2^(Nb-1);
xq   = min(max(round(x), qmin), qmax);

fid = fopen('mysignal.txt','w');
for k = 1:Nsamples
    v = xq(k);
    if v < 0, v = v + 2^Nb; end
    fprintf(fid, '%s\n', dec2bin(v, Nb));
end
fclose(fid);

save('reference.mat','clean','xq','NFIFO','Nb','fs');
fprintf('Scritti %d campioni in mysignal.txt (NFIFO = %d)\n', Nsamples, NFIFO);