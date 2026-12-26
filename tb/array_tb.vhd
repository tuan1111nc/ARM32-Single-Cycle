-- Run the same ROM with an independent memory model and asymmetric data.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity array_tb is end;
architecture verify of array_tb is
  subtype word is std_logic_vector(31 downto 0);
  type dataset is array(1 to 8) of natural;
  type suite is array(0 to 2) of dataset;
  constant samples:suite:=((1,3,5,7,9,11,2,4),(2,4,6,8,10,12,14,16),(1,3,5,7,9,11,13,15));
  signal sel:integer range 0 to 2:=0;
  signal clk,we:std_logic:='0';
  signal rst:std_logic:='1';
  signal pc,ins,addr,wd,rd,last_sum:word:=(others=>'0');
  function num(v:natural) return word is
  begin return std_logic_vector(to_unsigned(v,32)); end;
begin
  clk<=not clk after 20 ns;
  rom: entity work.imem port map(pc,ins);
  cpu: entity work.arm port map(clk,rst,'1',ins,rd,x"0",pc,addr,wd,open,we,open);
  process(addr,sel,last_sum)
  begin
    rd<=(others=>'0');
    for j in 1 to 8 loop
      if addr=num(4*j) then rd<=num(samples(sel)(j)); end if;
    end loop;
    if addr=num(64) then rd<=last_sum; end if;
  end process;
  process
    variable sum,odd,stores:natural;
    type scores is array(0 to 3) of natural;
    variable expected:scores;
  begin
    for k in samples'range loop
      rst<='1'; sel<=k; last_sum<=num(0);
      wait until rising_edge(clk); wait until falling_edge(clk);
      rst<='0'; sum:=0; odd:=0; stores:=0;
      for j in 1 to 8 loop
        sum:=sum+samples(k)(j); odd:=odd+samples(k)(j) mod 2;
      end loop;
      expected:=(sum,odd,8-odd,128+sum);
      for cycle in 1 to 74 loop
        wait until rising_edge(clk);
        if we='1' then
          assert stores<4 report "extra write" severity failure;
          assert addr=num(64+4*stores) and wd=num(expected(stores))
            report "incorrect alternate result" severity failure;
          if stores=0 then last_sum<=wd; end if;
          stores:=stores+1;
        end if;
      end loop;
      assert stores=4 and pc=num(96) report "incomplete run" severity failure;
      report "ARRAY sum=" & integer'image(sum) & " odd=" & integer'image(odd) & " even=" & integer'image(8-odd);
    end loop;
    report "PASS array_tb"; wait;
  end process;
end;
