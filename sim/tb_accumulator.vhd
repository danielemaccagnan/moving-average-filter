library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_accumulator is end tb_accumulator;

architecture test of tb_accumulator is
    constant Nb        : integer := 8;
    constant log2NFIFO : integer := 6;
    constant Nacc      : integer := Nb + log2NFIFO;
    signal clk, rst, en : std_logic := '0';
    signal datain, dataout : signed(Nacc-1 downto 0) := (others => '0');
    signal stop : boolean := false;

    component accumulator
        generic (Nb : integer; log2NFIFO : integer);
        port (clk, rst, en : in std_logic;
              datain  : in  signed(Nb+log2NFIFO-1 downto 0);
              dataout : out signed(Nb+log2NFIFO-1 downto 0));
    end component;
begin
    DUT : accumulator generic map (Nb, log2NFIFO)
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
        datain <= to_signed(10, Nacc); wait for 20 ns;
        assert dataout = 10 report "atteso 10" severity error;
        datain <= to_signed(25, Nacc); wait for 20 ns;
        assert dataout = 25 report "atteso 25" severity error;
        en <= '0'; datain <= to_signed(99, Nacc); wait for 20 ns;
        assert dataout = 25 report "con en=0 deve restare 25" severity error;
        en <= '1'; datain <= to_signed(-7, Nacc); wait for 20 ns;
        assert dataout = -7 report "atteso -7" severity error;
        rst <= '0';                   wait for 20 ns;
        assert dataout = 0 report "dopo il reset atteso 0" severity error;
        report "fine tb_accumulator" severity note;
        stop <= true; wait;
    end process;
end test;
