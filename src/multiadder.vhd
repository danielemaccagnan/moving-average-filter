-------------------------------------------------------------------------------
-- multiadder.vhd
-- Sommatore combinatorio a 3 ingressi che aggiorna la somma della media mobile:
--     S[n] = x[n] - x[n-NFIFO] + S[n-1]
-- I due campioni (Nb bit) vengono estesi di segno alla larghezza
-- dell'accumulatore (Nacc = Nb + log2NFIFO) con resize(): su SIGNED resize
-- replica il bit di segno, quindi il conto e' corretto anche coi negativi.
--
-- Progetto: Moving Average Filter - Informatica Industriale
-------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity multiadder is
    generic (
        Nb        : integer := 8;
        log2NFIFO : integer := 6
    );
    port (
        datain_fifo  : in  signed(Nb-1 downto 0);                 -- x[n]
        dataout_fifo : in  signed(Nb-1 downto 0);                 -- x[n-NFIFO]
        dataout_acc  : in  signed(Nb+log2NFIFO-1 downto 0);       -- S[n-1]
        dataout      : out signed(Nb+log2NFIFO-1 downto 0)        -- nuova somma S[n]
    );
end multiadder;

architecture rtl of multiadder is
    constant Nacc : integer := Nb + log2NFIFO;
begin
    dataout <= resize(datain_fifo, Nacc)
             - resize(dataout_fifo, Nacc)
             + dataout_acc;
end rtl;
