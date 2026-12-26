library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.rom_image.all;
entity imem is
  port(pc : in std_logic_vector(31 downto 0);
       ins : out std_logic_vector(31 downto 0));
end;
architecture rtl of imem is
begin
  ins<=program(to_integer(unsigned(pc(7 downto 2)))) when pc(31 downto 8)=x"000000" else x"EAFFFFFE";
end;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity dmem is
  port(clk,we : in std_logic;
       addr,wd : in std_logic_vector(31 downto 0);
       rd : out std_logic_vector(31 downto 0));
end;
architecture rtl of dmem is
  type ram_t is array(0 to 63) of std_logic_vector(31 downto 0);
  signal ram : ram_t := (1=>x"00000003",2=>x"00000007",3=>x"00000002",4=>x"00000008",
                         5=>x"00000005",6=>x"00000004",7=>x"00000006",8=>x"00000001",
                         others=>(others=>'0'));
  signal legal : std_logic;
begin
  legal<='1' when addr(31 downto 8)=x"000000" and addr(1 downto 0)="00" else '0';
  rd<=ram(to_integer(unsigned(addr(7 downto 2)))) when legal='1' else (others=>'0');
  process(clk)
  begin
    if rising_edge(clk) and we='1' and legal='1' then
      ram(to_integer(unsigned(addr(7 downto 2))))<=wd;
    end if;
  end process;
end;
