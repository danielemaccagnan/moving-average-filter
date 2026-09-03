-- tb_multiadder.vhd - testbench del modulo multiadder (combinatorio)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_multiadder is end tb_multiadder;

architecture test of tb_multiadder is
    constant Nb        : integer := 8;
    constant log2NFIFO : integer := 6;
    constant Nacc      : integer := Nb + log2NFIFO;
    signal x_new, x_old : signed(Nb-1 downto 0)   := (others => '0');
    signal acc, y       : signed(Nacc-1 downto 0) := (others => '0');

    component multiadder
        generic (Nb : integer; log2NFIFO : integer);
        port (datain_fifo  : in  signed(Nb-1 downto 0);
              dataout_fifo : in  signed(Nb-1 downto 0);
              dataout_acc  : in  signed(Nb+log2NFIFO-1 downto 0);
              dataout      : out signed(Nb+log2NFIFO-1 downto 0));
    end component;
begin
    DUT : multiadder generic map (Nb, log2NFIFO)
                     port map (x_new, x_old, acc, y);

    stim : process begin
        -- y = x_new - x_old + acc
        x_new <= to_signed(100, Nb); x_old <= to_signed(20, Nb); acc <= to_signed(500, Nacc);
        wait for 20 ns;   -- atteso: 100 - 20 + 500 = 580
        x_new <= to_signed(-50, Nb); x_old <= to_signed(30, Nb); acc <= to_signed(200, Nacc);
        wait for 20 ns;   -- atteso: -50 - 30 + 200 = 120
        x_new <= to_signed(10, Nb);  x_old <= to_signed(-40, Nb); acc <= to_signed(0, Nacc);
        wait for 20 ns;   -- atteso: 10 - (-40) + 0 = 50
        report "fine tb_multiadder" severity note; wait;
    end process;
end test;
