library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity regfile is
  port(clk,rst,we : in std_logic;
       ra,rb,rd,probe : in std_logic_vector(3 downto 0);
       pc8,wd : in std_logic_vector(31 downto 0);
       qa,qb,dbg : out std_logic_vector(31 downto 0));
end;
architecture rtl of regfile is
  type bank_t is array(0 to 15) of std_logic_vector(31 downto 0);
  signal bank : bank_t := (others=>(others=>'0'));
begin
  process(clk)
  begin
    if rising_edge(clk) then
      if rst='1' then bank<=(others=>(others=>'0'));
      elsif we='1' and rd/="1111" then bank(to_integer(unsigned(rd)))<=wd;
      end if;
    end if;
  end process;
  qa<=pc8 when ra="1111" else bank(to_integer(unsigned(ra)));
  qb<=pc8 when rb="1111" else bank(to_integer(unsigned(rb)));
  dbg<=pc8 when probe="1111" else bank(to_integer(unsigned(probe)));
end;
