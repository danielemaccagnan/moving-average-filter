function [v, nbit] = read_samples(filename)
rows = strsplit(strtrim(strrep(fileread(filename), char(13), '')), char(10));
bits = char(rows(:)) - '0';
nbit = size(bits, 2);
v    = bits * (2.^(nbit-1:-1:0)).';
neg  = v >= 2^(nbit-1);
v(neg) = v(neg) - 2^nbit;
end
