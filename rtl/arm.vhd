library ieee;
use ieee.std_logic_1164.all;
entity arm is
  port(clk,rst,ce : in std_logic;
       ins,readdata : in std_logic_vector(31 downto 0);
       probe : in std_logic_vector(3 downto 0);
       pc,aluresult,writedata,dbg : out std_logic_vector(31 downto 0);
       memwrite : out std_logic;
       flags : out std_logic_vector(3 downto 0));
end;
architecture structural of arm is
  signal pcsrc,regwrite,memtoreg,alusrc : std_logic;
  signal regsrc,immsrc,alucontrol : std_logic_vector(1 downto 0);
  signal alu_flags : std_logic_vector(3 downto 0);
begin
  cu: entity work.controller port map(clk,rst,ce,ins,alu_flags,pcsrc,regwrite,memwrite,
    memtoreg,alusrc,regsrc,immsrc,alucontrol,flags);
  dp: entity work.datapath port map(clk,rst,ce,pcsrc,regwrite,memtoreg,alusrc,
    regsrc,immsrc,alucontrol,ins,readdata,probe,alu_flags,pc,aluresult,writedata,dbg);
end;
