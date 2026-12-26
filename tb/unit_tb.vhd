library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity unit_tb is end;
architecture verify of unit_tb is
  subtype word is std_logic_vector(31 downto 0);
  signal a,b,y,imm,ins,pc,address,wd,dbg : word := (others=>'0');
  signal op : std_logic_vector(1 downto 0);
  signal f,status,probe : std_logic_vector(3 downto 0) := "0000";
  signal clk,we : std_logic := '0';
  signal rst,ce : std_logic := '1';
begin
  arith: entity work.alu port map(a,b,op,y,f);
  ext: entity work.extend port map(a(23 downto 0),op,imm);
  core: entity work.arm port map(clk,rst,ce,ins,x"00000024",probe,pc,address,wd,dbg,we,status);
  clk<=not clk after 10 ns;
  process
    procedure test(l,r:word; s:std_logic_vector(1 downto 0); result:word; fl:std_logic_vector(3 downto 0)) is
    begin
      a<=l; b<=r; op<=s; wait for 1 ns;
      assert y=result and f=fl report "ALU or NZCV mismatch" severity failure;
    end;
    procedure issue(code:word) is
    begin ins<=code; wait until rising_edge(clk); wait for 1 ns; end;
  begin
    test(x"7FFFFFFF",x"00000001","00",x"80000000","1001");
    test(x"FFFFFFFF",x"00000001","00",x"00000000","0110");
    test(x"80000000",x"00000001","01",x"7FFFFFFF","0011");
    test(x"00000000",x"00000001","01",x"FFFFFFFF","1000");
    test(x"00000005",x"00000005","01",x"00000000","0110");
    test(x"12340000",x"000000FF","10",x"00000000","0100");
    test(x"80000000",x"000000FF","11",x"800000FF","1000");
    a<=x"00FFFFFF"; op<="00"; wait for 1 ns; assert imm=x"000000FF" severity failure;
    op<="01"; wait for 1 ns; assert imm=x"00000FFF" severity failure;
    op<="10"; wait for 1 ns; assert imm=x"FFFFFFFC" severity failure;
    a<=x"00800000"; wait for 1 ns; assert imm=x"FE000000" severity failure;
    wait until falling_edge(clk); rst<='0'; probe<=x"1";
    issue(x"E2901005"); assert dbg=x"00000005" and status="0000" severity failure;
    issue(x"E2511005"); assert status="0110" and dbg=x"00000000" severity failure;
    issue(x"12911001"); assert status="0110" and dbg=x"00000000" severity failure;
    issue(x"E3911003"); assert status="0010" and dbg=x"00000003" severity failure;
    issue(x"E2111000"); assert status="0110" severity failure;
    issue(x"E280F043"); assert pc=x"00000040" severity failure;
    issue(x"E590F000"); assert pc=x"00000024" severity failure;
    ce<='0'; issue(x"E2901001"); assert status="0110" and pc=x"00000024" and dbg=x"00000000" severity failure;
    ce<='1'; issue(x"E1A0100F"); assert pc=x"00000028" and dbg=x"00000000" severity failure;
    issue(x"E2801101"); assert dbg=x"00000000" severity failure;
    issue(x"E080108F"); assert dbg=x"00000000" severity failure;
    report "PASS unit_tb"; wait;
  end process;
end;
