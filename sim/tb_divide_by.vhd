library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_divide_by is end tb_divide_by;

architecture test of tb_divide_by is
    constant Nb        : integer := 8;
    constant log2NFIFO : integer := 6;
    constant Nacc      : integer := Nb + log2NFIFO;
    signal clk, rst, en : std_logic := '0';
    signal datain, dataout : signed(Nacc-1 downto 0) := (others => '0');
    signal stop : boolean := false;

    component divide_by
        generic (Nb : integer; log2NFIFO : integer);
        port (clk, rst, en : in std_logic;
              datain  : in  signed(Nb+log2NFIFO-1 downto 0);
              dataout : out signed(Nb+log2NFIFO-1 downto 0));
    end component;
begin
    DUT : divide_by generic map (Nb, log2NFIFO)
                    port map (clk, rst, en, datain, dataout);

    clk_p : process begin
        while not stop loop
            clk <= '0'; wait for 10 ns;
            clk <= '1'; wait for 10 ns;
        end loop; wait;
    end process;

    stim : process begin
        rst <= '0'; en <= '0'; wait for 25 ns;
        rst <= '1'; en <= '1';
        datain <= to_signed(64,   Nacc); wait for 20 ns;
        assert dataout = 1 report "atteso 1" severity error;
        datain <= to_signed(640,  Nacc); wait for 20 ns;
        assert dataout = 10 report "atteso 10" severity error;
        datain <= to_signed(-128, Nacc); wait for 20 ns;
        assert dataout = -2 report "atteso -2" severity error;
        datain <= to_signed(0,    Nacc); wait for 20 ns;
        assert dataout = 0 report "atteso 0" severity error;
        report "fine tb_divide_by" severity note;
        stop <= true; wait;
    end process;
end test;
