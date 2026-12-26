"""Small two-pass assembler for the supported, unshifted A32 subset."""
import re
from pathlib import Path
root = Path(__file__).resolve().parents[1]
conditions = 'EQ NE CS CC MI PL VS VC HI LS GE LT GT LE AL'.split()
ops = {'AND':0, 'SUB':2, 'ADD':4, 'ORR':12}

def reg(s):
    if s == 'PC': return 15
    if not re.fullmatch(r'R(?:[0-9]|1[0-5])',s): raise ValueError(s)
    return int(s[1:])

def immediate(s, limit):
    if not s.startswith('#'): raise ValueError(s)
    v=int(s[1:],0)
    if not 0<=v<limit: raise ValueError(s)
    return v

def encode(line,pc,labels):
    name,args = line.upper().split(None,1)
    op = next(o for o in [*ops,'LDR','STR','B'] if name.startswith(o))
    suffix=name[len(op):]
    flags = op in ops and suffix.endswith('S') and suffix not in conditions
    if flags: suffix=suffix[:-1]
    base=conditions.index(suffix or 'AL')<<28
    if op=='B':
        offset=(labels[args.strip()]-pc-8)//4
        if not -(1<<23)<=offset<(1<<23): raise ValueError('branch too far')
        return base | 0x0a000000 | (offset & 0xffffff)
    rd,rn,src=[a.strip() for a in args.split(',')]
    if op in ('LDR','STR'):
        if not rn.startswith('[') or not src.endswith(']'): raise ValueError(line)
        n=immediate(src[:-1],4096)
        if n%4: raise ValueError('unaligned offset')
        return base | 0x05800000 | ((op=='LDR')<<20) | reg(rn[1:])<<16 | reg(rd)<<12 | n
    operand=(1<<25 | immediate(src,256)) if src.startswith('#') else reg(src)
    return base | ops[op]<<21 | int(flags)<<20 | reg(rn)<<16 | reg(rd)<<12 | operand

def build():
    lines=[]; labels={}
    for raw in (root/'asm/demo.s').read_text(encoding='utf8').splitlines():
        line=raw.partition(';')[0].strip()
        if ':' in line:
            label,line=line.split(':',1)
            if label.upper() in labels: raise ValueError(label)
            labels[label.upper()]=4*len(lines)
        if line.strip(): lines.append(line.strip())
    if not 0<len(lines)<=64: raise ValueError('ROM size')
    words=[encode(s,i*4,labels) for i,s in enumerate(lines)]
    (root/'asm/memfile.dat').write_text(''.join(f'{w:08X}\n' for w in words))
    (root/'asm/listing.txt').write_text(''.join(f'{i*4:04X}  {w:08X}  {s}\n' for i,(w,s) in enumerate(zip(words,lines))))
    # Re-read the image used for synthesis so no file I/O is needed in the FPGA.
    hex_words = (root/'asm/memfile.dat').read_text().split()
    body = ''.join(
        f'    {index} => x"{word}",  -- PC 0x{index * 4:04X}  {instruction}\n'
        for index, (word, instruction) in enumerate(zip(hex_words, lines))
    )
    (root/'rtl/rom_image.vhd').write_text('''-- Generated from asm/memfile.dat by scripts/assemble.py.
library ieee;
use ieee.std_logic_1164.all;
package rom_image is
  type rom_t is array (0 to 63) of std_logic_vector(31 downto 0);
  constant program : rom_t := (
'''+body+'''    others => x"EAFFFFFE");
end package;
''')
if __name__=='__main__': build()
