library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity multiadder is
    generic (
        Nb        : integer := 8;
        log2NFIFO : integer := 6
    );
    port (
        datain_fifo  : in  signed(Nb-1 downto 0);
        dataout_fifo : in  signed(Nb-1 downto 0);
        dataout_acc  : in  signed(Nb+log2NFIFO-1 downto 0);
        dataout      : out signed(Nb+log2NFIFO-1 downto 0)
    );
end multiadder;

architecture rtl of multiadder is
    constant Nacc : integer := Nb + log2NFIFO;
begin
    dataout <= resize(datain_fifo, Nacc)
             - resize(dataout_fifo, Nacc)
             + dataout_acc;
end rtl;
