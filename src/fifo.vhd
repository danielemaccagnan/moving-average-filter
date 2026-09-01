-------------------------------------------------------------------------------
-- fifo.vhd
-- Registro a scorrimento (shift register) di NFIFO celle da Nb bit.
-- Ad ogni colpo di clock (se en='1') il campione in ingresso din = x[n] entra
-- nella prima cella e tutti gli altri scorrono di una posizione.
-- L'uscita dout fornisce il campione piu' vecchio, x[n-NFIFO], cioe' quello
-- che sta per uscire dalla finestra della media mobile.
--
-- Progetto: Moving Average Filter - Informatica Industriale
-------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity fifo is
    generic (
        Nb        : integer := 8;   -- bit per campione
        log2NFIFO : integer := 6    -- NFIFO = 2^log2NFIFO celle
    );
    port (
        clk  : in  std_logic;
        rst  : in  std_logic;                 -- reset sincrono, attivo basso
        en   : in  std_logic;                 -- enable
        din  : in  signed(Nb-1 downto 0);     -- campione corrente x[n]
        dout : out signed(Nb-1 downto 0)      -- campione piu' vecchio x[n-NFIFO]
    );
end fifo;

architecture rtl of fifo is
    constant NFIFO : integer := 2**log2NFIFO;
    type mem_t is array (0 to NFIFO-1) of signed(Nb-1 downto 0);
    signal mem : mem_t := (others => (others => '0'));
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '0' then
                mem <= (others => (others => '0'));
            elsif en = '1' then
                mem(0) <= din;                 -- nuovo campione nella prima cella
                for i in 1 to NFIFO-1 loop
                    mem(i) <= mem(i-1);        -- tutti gli altri scorrono
                end loop;
            end if;
        end if;
    end process;

    dout <= mem(NFIFO-1);                      -- il piu' vecchio
end rtl;
