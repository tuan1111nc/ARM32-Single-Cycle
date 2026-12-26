library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity extend is
  port(field : in std_logic_vector(23 downto 0);
       sel : in std_logic_vector(1 downto 0);
       imm : out std_logic_vector(31 downto 0));
end;
architecture rtl of extend is
begin
  with sel select imm <=
    x"000000" & field(7 downto 0) when "00",
    x"00000" & field(11 downto 0) when "01",
    std_logic_vector(shift_left(resize(signed(field),32),2)) when "10",
    (others=>'0') when others;
end;
