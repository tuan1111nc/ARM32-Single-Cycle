library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity datapath is
  port(clk,rst,ce,pcsrc,regwrite,memtoreg,alusrc : in std_logic;
       regsrc,immsrc,alucontrol : in std_logic_vector(1 downto 0);
       ins,readdata : in std_logic_vector(31 downto 0);
       probe : in std_logic_vector(3 downto 0);
       alu_flags : out std_logic_vector(3 downto 0);
       pc,aluresult,writedata,dbg : out std_logic_vector(31 downto 0));
end;
architecture rtl of datapath is
  signal pc_q,pc4,pc8,srca,srcb,rd2,imm,y,result : std_logic_vector(31 downto 0) := (others=>'0');
  signal ra,rb : std_logic_vector(3 downto 0) := "0000";
begin
  pc<=pc_q;
  pc4<=std_logic_vector(unsigned(pc_q)+4);
  pc8<=std_logic_vector(unsigned(pc_q)+8);
  process(clk)
  begin
    if rising_edge(clk) then
      if rst='1' then pc_q<=(others=>'0');
      elsif ce='1' then
        if pcsrc='1' then pc_q<=result(31 downto 2) & "00";
        else pc_q<=pc4; end if;
      end if;
    end if;
  end process;
  ra<="1111" when regsrc(0)='1' else ins(19 downto 16);
  rb<=ins(15 downto 12) when regsrc(1)='1' else ins(3 downto 0);
  rf: entity work.regfile port map(clk,rst,regwrite,ra,rb,ins(15 downto 12),probe,pc8,result,srca,rd2,dbg);
  ex: entity work.extend port map(ins(23 downto 0),immsrc,imm);
  srcb<=imm when alusrc='1' else rd2;
  arith: entity work.alu port map(srca,srcb,alucontrol,y,alu_flags);
  result<=readdata when memtoreg='1' else y;
  aluresult<=y;
  writedata<=rd2;
end;
