library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity accumulator is
    generic (
        Nb        : integer := 8;
        log2NFIFO : integer := 6
    );
    port (
        clk     : in  std_logic;
        rst     : in  std_logic;
        en      : in  std_logic;
        datain  : in  signed(Nb+log2NFIFO-1 downto 0);
        dataout : out signed(Nb+log2NFIFO-1 downto 0)
    );
end accumulator;

architecture rtl of accumulator is
    signal reg : signed(Nb+log2NFIFO-1 downto 0) := (others => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '0' then
                reg <= (others => '0');
            elsif en = '1' then
                reg <= datain;
            end if;
        end if;
    end process;

    dataout <= reg;
end rtl;
