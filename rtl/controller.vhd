library ieee;
use ieee.std_logic_1164.all;
entity controller is
  port(clk,rst,ce : in std_logic;
       ins : in std_logic_vector(31 downto 0);
       alu_flags : in std_logic_vector(3 downto 0);
       pcsrc,regwrite,memwrite,memtoreg,alusrc : out std_logic;
       regsrc,immsrc,alucontrol : out std_logic_vector(1 downto 0);
       status : out std_logic_vector(3 downto 0));
end;
architecture rtl of controller is
  signal flags : std_logic_vector(3 downto 0) := "0000";
  signal dp,load,store,branch,valid_dp,commit,wr : std_logic;
  signal ctrl : std_logic_vector(1 downto 0);
  function passes(cond,f : std_logic_vector(3 downto 0)) return std_logic is
    variable n,z,c,v : std_logic;
  begin
    n:=f(3); z:=f(2); c:=f(1); v:=f(0);
    case cond is
      when "0000" => return z;
      when "0001" => return not z;
      when "0010" => return c;
      when "0011" => return not c;
      when "0100" => return n;
      when "0101" => return not n;
      when "0110" => return v;
      when "0111" => return not v;
      when "1000" => return c and not z;
      when "1001" => return not c or z;
      when "1010" => return n xnor v;
      when "1011" => return n xor v;
      when "1100" => return not z and (n xnor v);
      when "1101" => return z or (n xor v);
      when "1110" => return '1';
      when others => return '0';
    end case;
  end;
begin
  -- Main decoder: exclude shifts, rotated constants, indexing/writeback and BL.
  dp<='1' when ins(27 downto 26)="00" and
    ((ins(25)='1' and ins(11 downto 8)="0000") or
     (ins(25)='0' and ins(11 downto 4)=x"00")) else '0';
  load<='1' when ins(27 downto 20)=x"59" else '0';
  store<='1' when ins(27 downto 20)=x"58" else '0';
  branch<='1' when ins(27 downto 24)="1010" else '0';
  regsrc<=store & branch;
  immsrc<=branch & (load or store);
  alusrc<=load or store or branch or (dp and ins(25));
  memtoreg<=load;
  alu_decode: process(ins,dp)
  begin
    ctrl<="00"; valid_dp<='0';
    if dp='1' then
      valid_dp<='1';
      case ins(24 downto 21) is
        when "0100" => ctrl<="00";
        when "0010" => ctrl<="01";
        when "0000" => ctrl<="10";
        when "1100" => ctrl<="11";
        when others => valid_dp<='0';
      end case;
    end if;
  end process;
  alucontrol<=ctrl;
  commit<=ce and not rst and passes(ins(31 downto 28),flags);
  wr<=commit and (valid_dp or load);
  regwrite<=wr when ins(15 downto 12)/="1111" else '0';
  pcsrc<=commit and branch when ins(15 downto 12)/="1111" else (commit and branch) or wr;
  memwrite<=commit and store;
  status<=flags;
  process(clk)
  begin
    if rising_edge(clk) then
      if rst='1' then flags<="0000";
      elsif commit='1' and valid_dp='1' and ins(20)='1' then
        flags(3 downto 2)<=alu_flags(3 downto 2);
        if ctrl(1)='0' then flags(1 downto 0)<=alu_flags(1 downto 0); end if;
      end if;
    end if;
  end process;
end;
