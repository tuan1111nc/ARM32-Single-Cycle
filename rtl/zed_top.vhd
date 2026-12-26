library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library unisim;
use unisim.vcomponents.all;
entity zed_top is
  generic(debounce_ticks : positive := 250000);
  port(clk100,btnc,btnu : in std_logic;
       sw : in std_logic_vector(7 downto 0);
       led : out std_logic_vector(7 downto 0));
end;
architecture rtl of zed_top is
  signal phase : std_logic := '0';
  signal div_clk : std_logic := '0';
  signal clk,ce : std_logic;
  signal meta,sync : std_logic_vector(9 downto 0) := "1000000000";
  attribute async_reg : string;
  attribute async_reg of meta,sync : signal is "TRUE";
  signal rst : std_logic := '1';
  signal stable,step : std_logic := '0';
  signal count : natural range 0 to debounce_ticks-1 := 0;
  signal pc,y,wd,dbg : std_logic_vector(31 downto 0);
  signal we : std_logic;
  signal last_data,last_addr : std_logic_vector(7 downto 0) := x"00";
begin
  -- Free-running divide by four. No pushbutton is used as a clock.
  process(clk100)
  begin
    if rising_edge(clk100) then
      phase<=not phase;
      if phase='1' then div_clk<=not div_clk; end if;
    end if;
  end process;
  cpu_clock: BUFG port map(I=>div_clk,O=>clk);
  process(clk)
  begin
    if rising_edge(clk) then
      meta<=btnc & btnu & sw;
      sync<=meta;
      rst<=sync(9);
      step<='0';
      if rst='1' then count<=0; stable<='0';
      elsif sync(8)=stable then count<=0;
      elsif count=debounce_ticks-1 then
        stable<=sync(8); step<=sync(8); count<=0;
      else count<=count+1; end if;
    end if;
  end process;
  ce<=(not sync(7)) or step;
  system_i: entity work.top port map(clk,rst,ce,sync(3 downto 0),pc,open,y,wd,open,dbg,we,open);
  process(clk)
  begin
    if rising_edge(clk) then
      if rst='1' then last_data<=x"00"; last_addr<=x"00";
      elsif we='1' then last_data<=wd(7 downto 0); last_addr<=y(7 downto 0); end if;
    end if;
  end process;
  process(sync,last_data,last_addr,pc,dbg,y)
  begin
    case sync(6 downto 5) is
      when "00" =>
        if sync(4)='0' then led<=last_data; else led<=last_addr; end if;
      when "01" => led<=pc(7 downto 0);
      when "10" => led<=dbg(7 downto 0);
      when others => led<=y(7 downto 0);
    end case;
  end process;
end;
