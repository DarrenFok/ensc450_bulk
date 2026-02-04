library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity FIR_RI is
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
end FIR_RI;

architecture behavioral of FIR_RI is

  --------------------------------------------------------------------------
  -- Types
  --------------------------------------------------------------------------
  type shift_reg_type is array (0 to tap-1) of signed(input_width-1 downto 0);
  type coef_type      is array (1 to tap)   of signed(coef_width-1 downto 0);
  type mult_type      is array (0 to tap-1) of signed(input_width+coef_width-1 downto 0);
  type add_type       is array (0 to tap-1) of signed(input_width+coef_width+guard-1 downto 0);

  --------------------------------------------------------------------------
  -- Coefficients (same values as your hex, just correctly sized)
  --------------------------------------------------------------------------
  constant coeficient : coef_type :=
  (
    to_signed(  1, coef_width),
    to_signed(  1, coef_width),
    to_signed(  1, coef_width),
    to_signed( -1, coef_width),
    to_signed( -6, coef_width),
    to_signed( -9, coef_width),
    to_signed( -4, coef_width),
    to_signed( 14, coef_width),
    to_signed( 42, coef_width),
    to_signed( 68, coef_width),
    to_signed( 78, coef_width),
    to_signed( 68, coef_width),
    to_signed( 42, coef_width),
    to_signed( 14, coef_width),
    to_signed( -4, coef_width),
    to_signed( -9, coef_width),
    to_signed( -6, coef_width),
    to_signed( -1, coef_width),
    to_signed(  1, coef_width),
    to_signed(  1, coef_width),
    to_signed(  1, coef_width)
  );

  --------------------------------------------------------------------------
  -- Signals
  --------------------------------------------------------------------------
  signal shift_reg : shift_reg_type;
  signal mult      : mult_type;
  signal add_acc   : add_type;

begin

  process(Clk, reset)
  begin
    if reset = '1' then
      for i in 0 to tap-1 loop
        shift_reg(i) <= (others => '0');
        mult(i)      <= (others => '0');
        add_acc(i)   <= (others => '0');
      end loop;
      Dout <= (others => '0');

    elsif rising_edge(Clk) then

      -- Shift register
      shift_reg(0) <= signed(Din);
      for i in 1 to tap-1 loop
        shift_reg(i) <= shift_reg(i-1);
      end loop;

      -- FIR math
      for i in 0 to tap-1 loop
        mult(i) <= resize(shift_reg(i), input_width+coef_width) * coeficient(i+1);

        if i = 0 then
          add_acc(i) <= resize(mult(i), add_acc(i)'length);
        else
          add_acc(i) <= add_acc(i-1) + resize(mult(i), add_acc(i)'length);
        end if;
      end loop;

      -- Output truncation (LSBs)
      Dout <= std_logic_vector(add_acc(tap-1)(output_width-1 downto 0));

    end if;
  end process;

end architecture;
