library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
  port(a,b : in std_logic_vector(31 downto 0);
       op : in std_logic_vector(1 downto 0);
       y : out std_logic_vector(31 downto 0);
       nzcv : out std_logic_vector(3 downto 0));
end;
architecture rtl of alu is
begin
  process(a,b,op)
    variable t : unsigned(32 downto 0);
    variable r : std_logic_vector(31 downto 0);
    variable c,v,z : std_logic;
  begin
    c:='0'; v:='0';
    case op is
      when "00" | "01" =>
        if op(0)='1' then
          t:=('0' & unsigned(a)) + ('0' & unsigned(not b)) + 1;
        else
          t:=('0' & unsigned(a)) + ('0' & unsigned(b));
        end if;
        r:=std_logic_vector(t(31 downto 0)); c:=t(32);
        v:=(a(31) xor r(31)) and not (a(31) xor b(31) xor op(0));
      when "10" => r:=a and b;
      when others => r:=a or b;
    end case;
    if r=x"00000000" then z:='1'; else z:='0'; end if;
    y<=r; nzcv<=r(31) & z & c & v;
  end process;
end;
