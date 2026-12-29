library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity divide_by is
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
end divide_by;

architecture rtl of divide_by is
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '0' then
                dataout <= (others => '0');
            elsif en = '1' then
                dataout <= shift_right(datain, log2NFIFO);
            end if;
        end if;
    end process;
end rtl;
