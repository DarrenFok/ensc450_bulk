library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity TB_FIR is
end TB_FIR;

architecture behavioral of TB_FIR is

  component FIR_RI is
    generic (
      input_width  : integer := 512;
      output_width : integer := 1024;
      coef_width   : integer := 512;
      tap          : integer := 21;
      guard        : integer := 5
    );
    port (
      Din   : in  std_logic_vector(input_width-1 downto 0);
      Clk   : in  std_logic;
      reset : in  std_logic;
      Dout  : out std_logic_vector(output_width-1 downto 0)
    );
  end component;

  signal Din          : std_logic_vector(511 downto 0);
  signal Dout         : std_logic_vector(1023 downto 0);
  signal Clk          : std_logic := '0';
  signal reset        : std_logic := '1';
  signal output_ready : std_logic := '0';

  file my_input  : text open read_mode  is "input101.txt";
  file my_output : text open write_mode is "output101_functional_sim.txt";

begin

  --------------------------------------------------------------------------
  -- DUT
  --------------------------------------------------------------------------
  FIR_int : FIR_RI
    generic map (
      input_width  => 512,
      output_width => 1024,
      coef_width   => 512,
      tap          => 21,
      guard        => 5
    )
    port map (
      Din   => Din,
      Clk   => Clk,
      reset => reset,
      Dout  => Dout
    );

  --------------------------------------------------------------------------
  -- Clock
  --------------------------------------------------------------------------
  clk_process : process
  begin
    Clk <= '0';
    wait for 10 ns;
    Clk <= '1';
    wait for 10 ns;
  end process;

  --------------------------------------------------------------------------
  -- Reset
  --------------------------------------------------------------------------
  reset <= '1', '0' after 200 ns;

  --------------------------------------------------------------------------
  -- Input stimulus
  --------------------------------------------------------------------------
  process(Clk)
    variable my_input_line : line;
    variable input1        : integer;
  begin
    if rising_edge(Clk) then
      if reset = '1' then
        Din          <= (others => '0');
        output_ready <= '0';
      else
        if not endfile(my_input) then
          readline(my_input, my_input_line);
          read(my_input_line, input1);
          Din <= std_logic_vector(resize(to_signed(input1, 32), 512));
          output_ready <= '1';
        else
          output_ready <= '0';
        end if;
      end if;
    end if;
  end process;

  --------------------------------------------------------------------------
  -- Output capture (write lower 32 bits)
  --------------------------------------------------------------------------
  process(Clk)
    variable my_output_line : line;
  begin
    if falling_edge(Clk) then
      if output_ready = '1' then
        write(my_output_line, to_integer(signed(Dout(31 downto 0))));
        writeline(my_output, my_output_line);
      end if;
    end if;
  end process;

end architecture;
