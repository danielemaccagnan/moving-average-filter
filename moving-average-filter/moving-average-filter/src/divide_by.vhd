-------------------------------------------------------------------------------
-- divide_by.vhd
-- Divisione per NFIFO = 2^log2NFIFO.
-- Dividere per una potenza di due equivale a uno SHIFT a destra:
-- su un tipo SIGNED lo shift_right e' ARITMETICO (replica il bit di segno),
-- quindi la divisione resta corretta anche se la somma fosse negativa.
--
-- Progetto: Moving Average Filter - Informatica Industriale
-------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity divide_by is
    generic (
        Nb        : integer := 14;  -- larghezza dell'accumulatore (= Nb_dato + log2NFIFO)
        log2NFIFO : integer := 6    -- divide per NFIFO = 2^log2NFIFO  (qui NFIFO = 64)
    );
    port (
        clk     : in  std_logic;
        rst     : in  std_logic;                 -- reset sincrono, attivo basso ('0' = reset)
        en      : in  std_logic;                 -- enable
        datain  : in  signed(Nb-1 downto 0);     -- somma accumulata  S[n]
        dataout : out signed(Nb-1 downto 0)      -- media = S[n] / 2^log2NFIFO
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
                -- divisione per 2^log2NFIFO: shift aritmetico a destra
                dataout <= shift_right(datain, log2NFIFO);
            end if;
        end if;
    end process;
end rtl;
