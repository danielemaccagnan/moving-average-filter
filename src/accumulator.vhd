-------------------------------------------------------------------------------
-- accumulator.vhd
-- Registro (PIPO) che mantiene la somma corrente S[n] della media mobile.
-- Se en='1' memorizza il nuovo valore prodotto dal multiadder; se rst='0'
-- azzera. Larghezza = Nacc = Nb + log2NFIFO (per non avere overflow).
--
-- Progetto: Moving Average Filter - Informatica Industriale
-------------------------------------------------------------------------------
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
        rst     : in  std_logic;                          -- reset sincrono, attivo basso
        en      : in  std_logic;
        datain  : in  signed(Nb+log2NFIFO-1 downto 0);    -- somma dal multiadder
        dataout : out signed(Nb+log2NFIFO-1 downto 0)     -- somma corrente S[n]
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
