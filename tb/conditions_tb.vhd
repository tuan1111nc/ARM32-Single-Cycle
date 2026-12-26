library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity conditions_tb is end;
architecture verify of conditions_tb is
  signal clk,we : std_logic := '0';
  signal ins : std_logic_vector(31 downto 0);
  signal f,s : std_logic_vector(3 downto 0);
begin
  dut: entity work.controller port map(clk,'0','1',ins,f,open,open,we,open,open,open,open,open,s);
  process
    variable n,z,c,v,ok:boolean;
  begin
    for j in 0 to 15 loop
      n:=j>=8; z:=(j mod 8)>=4; c:=(j mod 4)>=2; v:=(j mod 2)=1;
      ins<=x"E2900001"; f<=std_logic_vector(to_unsigned(j,4));
      wait for 2 ns; clk<='1'; wait for 2 ns; clk<='0';
      assert s=f severity failure;
      for k in 0 to 15 loop
        ins<=std_logic_vector(to_unsigned(k,4)) & x"5800004";
        case k/2 is
          when 0=>ok:=z;
          when 1=>ok:=c;
          when 2=>ok:=n;
          when 3=>ok:=v;
          when 4=>ok:=c and not z;
          when 5=>ok:=n=v;
          when 6=>ok:=(not z) and (n=v);
          when others=>ok:=true;
        end case;
        if k mod 2=1 then ok:=not ok; end if;
        wait for 2 ns;
        assert (ok and we='1') or (not ok and we='0') report "condition mismatch" severity failure;
      end loop;
    end loop;
    report "PASS conditions_tb"; wait;
  end process;
end;
