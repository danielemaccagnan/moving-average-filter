library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_fifo is end tb_fifo;

architecture test of tb_fifo is
    constant Nb        : integer := 8;
    constant log2NFIFO : integer := 2;
    signal clk, rst, en : std_logic := '0';
    signal din, dout : signed(Nb-1 downto 0) := (others => '0');
    signal stop : boolean := false;

    component fifo
        generic (Nb : integer; log2NFIFO : integer);
        port (clk, rst, en : in std_logic;
              din  : in  signed(Nb-1 downto 0);
              dout : out signed(Nb-1 downto 0));
    end component;
begin
    DUT : fifo generic map (Nb, log2NFIFO)
               port map (clk, rst, en, din, dout);

    clk_p : process begin
        while not stop loop
            clk <= '0'; wait for 10 ns;
            clk <= '1'; wait for 10 ns;
        end loop; wait;
    end process;

    stim : process begin
        rst <= '0'; en <= '0'; wait for 25 ns;
        rst <= '1'; en <= '1';
        din <= to_signed(11, Nb); wait for 20 ns;
        din <= to_signed(22, Nb); wait for 20 ns;
        din <= to_signed(33, Nb); wait for 20 ns;
        din <= to_signed(44, Nb); wait for 20 ns;
        assert dout = 11 report "atteso 11 dopo 4 colpi di clock" severity error;
        din <= to_signed(0,  Nb); wait for 20 ns;
        assert dout = 22 report "atteso 22" severity error;
        wait for 20 ns;
        assert dout = 33 report "atteso 33" severity error;
        wait for 20 ns;
        assert dout = 44 report "atteso 44" severity error;
        wait for 20 ns;
        assert dout = 0 report "atteso 0" severity error;
        report "fine tb_fifo" severity note;
        stop <= true; wait;
    end process;
end test;
