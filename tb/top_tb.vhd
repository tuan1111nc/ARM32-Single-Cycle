library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity top_tb is end;
architecture verify of top_tb is
  signal clk,ce,we : std_logic := '0';
  signal rst : std_logic := '1';
  signal probe,flags : std_logic_vector(3 downto 0) := "0000";
  signal pc,ins,y,wd,rd,dbg : std_logic_vector(31 downto 0);
  type vec is array(natural range <>) of natural;
  constant data : vec := (3,7,2,8,5,4,6,1);
  constant addresses : vec := (64,68,72,76);
  constant values : vec := (36,4,4,164);
  function w(x:natural) return std_logic_vector is
  begin return std_logic_vector(to_unsigned(x,32)); end;
begin
  dut: entity work.top port map(clk,rst,ce,probe,pc,ins,y,wd,rd,dbg,we,flags);
  clk<=not clk after 20 ns;
  process
    variable sum,odd,stores : natural := 0;
    procedure checkreg(n,v:natural) is
    begin
      probe<=std_logic_vector(to_unsigned(n,4)); wait for 1 ns;
      assert dbg=w(v) report "wrong register R" & integer'image(n) severity failure;
    end;
    procedure tick(addr:natural) is
    begin
      wait until rising_edge(clk);
      assert pc=w(addr) report "bad PC at expected " & integer'image(addr) severity failure;
      if addr=60 or addr=64 or addr=68 or addr=92 then
        assert we='1' and y=w(addresses(stores)) and wd=w(values(stores)) report "bad store" severity failure;
        report "STORE address=" & integer'image(addresses(stores)) & " value=" & integer'image(values(stores));
        stores:=stores+1;
      else assert we='0' report "spurious write" severity failure;
      end if;
      wait for 1 ns;
    end;
  begin
    wait for 80 ns; rst<='0'; ce<='1';
    for k in 0 to 4 loop tick(4*k); end loop;
    for j in data'range loop
      tick(20); checkreg(5,data(j));
      tick(24); sum:=sum+data(j); checkreg(3,sum);
      tick(28); tick(32); odd:=odd+data(j) mod 2; checkreg(4,odd);
      tick(36); checkreg(1,4*(j+1));
      tick(40); checkreg(2,7-j);
      if j=7 then assert flags="0110" severity failure;
      else assert flags="0010" severity failure; end if;
      tick(44);
    end loop;
    tick(48); tick(52); tick(56); checkreg(7,4);
    ce<='0'; wait until rising_edge(clk);
    assert pc=w(60) and we='0' report "store while paused" severity failure;
    ce<='1';
    tick(60); tick(64); tick(68); tick(72); checkreg(8,sum);
    tick(76); tick(80); checkreg(10,164); tick(84); tick(92);
    for k in 1 to 3 loop tick(96); end loop;
    checkreg(15,104);
    assert stores=4 severity failure;
    rst<='1'; tick(96); checkreg(10,0);
    assert pc=w(0) and flags="0000" severity failure;
    report "PASS top_tb";
    wait;
  end process;
end;
