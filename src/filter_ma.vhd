library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity filter_ma is
    generic (
        Nb        : integer := 8;
        log2NFIFO : integer := 6
    );
    port (
        clk  : in  std_logic;
        rst  : in  std_logic;
        en   : in  std_logic;
        din  : in  signed(Nb-1 downto 0);
        dout : out signed(Nb+log2NFIFO-1 downto 0)
    );
end filter_ma;

architecture struct of filter_ma is
    constant Nacc : integer := Nb + log2NFIFO;
    signal fifo_out : signed(Nb-1 downto 0);
    signal madd_out : signed(Nacc-1 downto 0);
    signal acc_out  : signed(Nacc-1 downto 0);

    component fifo
        generic (Nb : integer; log2NFIFO : integer);
        port (clk, rst, en : in std_logic;
              din  : in  signed(Nb-1 downto 0);
              dout : out signed(Nb-1 downto 0));
    end component;

    component multiadder
        generic (Nb : integer; log2NFIFO : integer);
        port (datain_fifo  : in  signed(Nb-1 downto 0);
              dataout_fifo : in  signed(Nb-1 downto 0);
              dataout_acc  : in  signed(Nb+log2NFIFO-1 downto 0);
              dataout      : out signed(Nb+log2NFIFO-1 downto 0));
    end component;

    component accumulator
        generic (Nb : integer; log2NFIFO : integer);
        port (clk, rst, en : in std_logic;
              datain  : in  signed(Nb+log2NFIFO-1 downto 0);
              dataout : out signed(Nb+log2NFIFO-1 downto 0));
    end component;

    component divide_by
        generic (Nb : integer; log2NFIFO : integer);
        port (clk, rst, en : in std_logic;
              datain  : in  signed(Nb+log2NFIFO-1 downto 0);
              dataout : out signed(Nb+log2NFIFO-1 downto 0));
    end component;

begin
    U_FIFO : fifo
        generic map (Nb, log2NFIFO)
        port map (clk, rst, en, din, fifo_out);

    U_MADD : multiadder
        generic map (Nb, log2NFIFO)
        port map (din, fifo_out, acc_out, madd_out);

    U_ACC : accumulator
        generic map (Nb, log2NFIFO)
        port map (clk, rst, en, madd_out, acc_out);

    U_DIV : divide_by
        generic map (Nb, log2NFIFO)
        port map (clk, rst, en, acc_out, dout);
end struct;
