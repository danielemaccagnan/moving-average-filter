library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity fifo is
    generic (
        Nb        : integer := 8;
        log2NFIFO : integer := 6
    );
    port (
        clk  : in  std_logic;
        rst  : in  std_logic;
        en   : in  std_logic;
        din  : in  signed(Nb-1 downto 0);
        dout : out signed(Nb-1 downto 0)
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
                mem(0) <= din;
                for i in 1 to NFIFO-1 loop
                    mem(i) <= mem(i-1);
                end loop;
            end if;
        end if;
    end process;

    dout <= mem(NFIFO-1);
end rtl;
