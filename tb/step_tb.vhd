library ieee;
use ieee.std_logic_1164.all;
entity step_tb is end;
architecture verify of step_tb is
  signal clk,btn : std_logic := '0';
  signal rst : std_logic := '1';
  signal led : std_logic_vector(7 downto 0);
begin
  dut: entity work.zed_top generic map(debounce_ticks=>4) port map(clk,rst,btn,x"A0",led);
  clk<=not clk after 5 ns;
  process
  begin
    wait for 500 ns; rst<='0'; wait for 400 ns;
    assert led=x"00" severity failure;
    btn<='1'; wait for 60 ns; btn<='0'; wait for 500 ns;
    assert led=x"00" report "bounce" severity failure;
    btn<='1'; wait for 800 ns; assert led=x"04" report "step" severity failure;
    wait for 600 ns; assert led=x"04" report "hold" severity failure;
    btn<='0'; wait for 500 ns; btn<='1'; wait for 500 ns;
    assert led=x"08" report "second step" severity failure;
    report "PASS step_tb";
    wait;
  end process;
end;
