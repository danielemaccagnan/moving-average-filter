fs = 1000;  f0 = 20;  A = 60;
LAT = 3;

[x, Nb] = read_samples(fullfile('..','data','mysignal.txt'));
clean   = A*sin(2*pi*f0*(0:numel(x)-1).'/fs);

for NFIFO = [32 64 128]
    [y, Nacc] = read_samples(fullfile('..','data',sprintf('output_%d.txt',NFIFO)));
    if 2^(Nacc-Nb) ~= NFIFO
        error('output_%d.txt viene da una simulazione con NFIFO = %d', NFIFO, 2^(Nacc-Nb));
    end

    yref   = floor( filter(ones(1,NFIFO), 1, x) / NFIFO );
    errori = sum( y(LAT+1:end) ~= yref(1:end-LAT) );

    d  = floor((NFIFO-1)/2) + LAT;
    ya = y(d+1:end);
    cl = clean(1:numel(ya));
    xi = x(1:numel(ya));

    guad = (ya'*cl) / (cl'*cl);
    ys   = ya * (ya'*cl) / (ya'*ya);

    snr_in  = 10*log10( sum(cl.^2) / sum((xi-cl).^2) );
    snr_out = 10*log10( sum(cl.^2) / sum((ys-cl).^2) );
    fprintf(['NFIFO=%3d  errori=%d  ritardo=%d  guadagno=%+.2f  ' ...
             'SNRin=%.2f dB  SNRout=%.2f dB  miglioramento=%+.2f dB\n'], ...
             NFIFO, errori, d, guad, snr_in, snr_out, snr_out-snr_in);

    k = 401:800;
    fig = figure('visible','off','position',[0 0 800 640]);
    subplot(2,1,1);
    plot(k, xi(k), 'color', [.65 .72 .78]); hold on;
    plot(k, ya(k), 'color', [.85 .33 .10], 'linewidth', 2); grid on;
    axis([400 800 -130 130]); set(gca,'fontsize',16); ylabel('livelli');
    title(sprintf('NFIFO = %d: ingresso e uscita (arancio)', NFIFO), 'fontsize', 18);
    subplot(2,1,2);
    plot(k, cl(k), 'k', 'linewidth', 1.5); hold on;
    plot(k, ys(k), 'color', [.85 .33 .10], 'linewidth', 2); grid on;
    axis([400 800 -130 130]); set(gca,'fontsize',16); xlabel('campione'); ylabel('livelli');
    title('Segnale utile (nero) e uscita in scala', 'fontsize', 18);
    print(fig, '-dpng', '-r110', fullfile('..','docs',sprintf('ninfo%d.png',NFIFO)));
    close(fig);
end
