library ieee;
use ieee.std_logic_1164.all;
entity top is
  port(clk,rst,ce : in std_logic;
       probe : in std_logic_vector(3 downto 0);
       pc,ins,aluresult,writedata,readdata,dbg : out std_logic_vector(31 downto 0);
       memwrite : out std_logic;
       flags : out std_logic_vector(3 downto 0));
end;
architecture structural of top is
  signal p,i,y,w,r : std_logic_vector(31 downto 0);
  signal we : std_logic;
begin
  rom: entity work.imem port map(p,i);
  cpu: entity work.arm port map(clk,rst,ce,i,r,probe,p,y,w,dbg,we,flags);
  ram: entity work.dmem port map(clk,we,y,w,r);
  pc<=p; ins<=i; aluresult<=y; writedata<=w; readdata<=r; memwrite<=we;
end;
