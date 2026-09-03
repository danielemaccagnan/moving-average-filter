-------------------------------------------------------------------------------
-- tb_filter_ma.vhd - testbench del filtro completo.
-- Legge i campioni da  mysignal.txt  (una stringa binaria a Nb bit per riga,
-- MSB a sinistra), li manda al filtro e scrive l'uscita in
-- output_results_filtered.txt (stringa binaria a Nacc bit per riga).
-- I due file vanno tenuti nella cartella di simulazione di Vivado.
-------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.TEXTIO.ALL;

entity tb_filter_ma is
    generic (
        Nb        : integer := 8;
        log2NFIFO : integer := 6            -- 6=NFIFO64, 5=NFIFO32, 7=NFIFO128
    );
end tb_filter_ma;

architecture test of tb_filter_ma is
    constant Nacc : integer := Nb + log2NFIFO;
    constant Tclk : time := 20 ns;
    signal clk, rst, en : std_logic := '0';
    signal din  : signed(Nb-1 downto 0)   := (others => '0');
    signal dout : signed(Nacc-1 downto 0);
    signal sim_done : boolean := false;

    component filter_ma
        generic (Nb : integer; log2NFIFO : integer);
        port (clk, rst, en : in std_logic;
              din  : in  signed(Nb-1 downto 0);
              dout : out signed(Nb+log2NFIFO-1 downto 0));
    end component;
begin
    DUT : filter_ma generic map (Nb, log2NFIFO)
                    port map (clk, rst, en, din, dout);

    -- clock
    clk_p : process begin
        while not sim_done loop
            clk <= '0'; wait for Tclk/2;
            clk <= '1'; wait for Tclk/2;
        end loop; wait;
    end process;

    -- reset ed enable
    stim : process begin
        rst <= '0'; en <= '0';
        wait for 2*Tclk; rst <= '1';
        wait for   Tclk; en  <= '1';
        wait;
    end process;

    -- lettura ingresso / scrittura uscita
    io : process
        file infile  : text open read_mode  is "mysignal.txt";
        file outfile : text open write_mode is "output_results_filtered.txt";
        variable L, Lo   : line;
        variable ch      : character;
        variable slv_in  : std_logic_vector(Nb-1 downto 0);
        variable slv_out : std_logic_vector(Nacc-1 downto 0);
    begin
        wait until en = '1';
        while not endfile(infile) loop
            wait until rising_edge(clk);
            -- legge una riga = Nb caratteri '0'/'1' (MSB per primo)
            readline(infile, L);
            for i in Nb-1 downto 0 loop
                read(L, ch);
                if ch = '1' then slv_in(i) := '1'; else slv_in(i) := '0'; end if;
            end loop;
            din <= signed(slv_in);
            -- scrive l'uscita corrente come stringa binaria
            slv_out := std_logic_vector(dout);
            for i in Nacc-1 downto 0 loop
                if slv_out(i) = '1' then write(Lo, character'('1'));
                else                     write(Lo, character'('0')); end if;
            end loop;
            writeline(outfile, Lo);
        end loop;
        report "simulazione terminata" severity note;
        sim_done <= true; wait;
    end process;
end test;
