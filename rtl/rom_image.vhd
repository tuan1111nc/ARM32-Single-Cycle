-- Generated from asm/memfile.dat by scripts/assemble.py.
library ieee;
use ieee.std_logic_1164.all;
package rom_image is
  type rom_t is array (0 to 63) of std_logic_vector(31 downto 0);
  constant program : rom_t := (
    0 => x"E04F000F",  -- PC 0x0000  SUB   r0, pc, pc
    1 => x"E2801000",  -- PC 0x0004  ADD   r1, r0, #0
    2 => x"E2802008",  -- PC 0x0008  ADD   r2, r0, #8
    3 => x"E0003000",  -- PC 0x000C  AND   r3, r0, r0
    4 => x"E3804000",  -- PC 0x0010  ORR   r4, r0, #0
    5 => x"E5915004",  -- PC 0x0014  LDR   r5, [r1, #4]
    6 => x"E0833005",  -- PC 0x0018  ADD   r3, r3, r5
    7 => x"E2056001",  -- PC 0x001C  AND   r6, r5, #1
    8 => x"E0844006",  -- PC 0x0020  ADD   r4, r4, r6
    9 => x"E2811004",  -- PC 0x0024  ADD   r1, r1, #4
    10 => x"E2522001",  -- PC 0x0028  SUBS  r2, r2, #1
    11 => x"1AFFFFF8",  -- PC 0x002C  BNE   loop
    12 => x"1580503C",  -- PC 0x0030  STRNE r5, [r0, #60]
    13 => x"E2807008",  -- PC 0x0034  ADD   r7, r0, #8
    14 => x"E0477004",  -- PC 0x0038  SUB   r7, r7, r4
    15 => x"E5803040",  -- PC 0x003C  STR   r3, [r0, #64]
    16 => x"E5804044",  -- PC 0x0040  STR   r4, [r0, #68]
    17 => x"E5807048",  -- PC 0x0044  STR   r7, [r0, #72]
    18 => x"E5908040",  -- PC 0x0048  LDR   r8, [r0, #64]
    19 => x"E3809080",  -- PC 0x004C  ORR   r9, r0, #128
    20 => x"E189A008",  -- PC 0x0050  ORR   r10, r9, r8
    21 => x"EA000000",  -- PC 0x0054  B     finish
    22 => x"E580003C",  -- PC 0x0058  STR   r0, [r0, #60]
    23 => x"E580A04C",  -- PC 0x005C  STR   r10, [r0, #76]
    24 => x"EAFFFFFE",  -- PC 0x0060  B     stop
    others => x"EAFFFFFE");
end package;
