Nb        = 8;
Nsamples  = 2048;
fs        = 1000;
f0        = 20;
A         = 60;
noise_std = 30;

outfile = fullfile('..','data','mysignal.txt');
if exist(outfile,'file')
    error('mysignal.txt esiste gia'': spostalo prima di generarne uno nuovo.');
end

n     = (0:Nsamples-1).';
clean = A*sin(2*pi*f0*n/fs);
x     = clean + noise_std*randn(Nsamples,1);

xq = min(max(round(x), -2^(Nb-1)), 2^(Nb-1)-1);

fid = fopen(outfile,'w');
for k = 1:Nsamples
    v = xq(k);
    if v < 0, v = v + 2^Nb; end
    fprintf(fid, '%s\n', dec2bin(v, Nb));
end
fclose(fid);
fprintf('Scritti %d campioni in %s\n', Nsamples, outfile);
