# Lista e índice de un brres (carpetas -> nombre -> posición)
import struct
def grupos(d):
    U=lambda f,o:struct.unpack('>'+f,d[o:o+struct.calcsize(f)])
    assert d[:4]==b'bres',d[:4]
    r=U('H',12)[0]
    def st(o): return d[o:d.index(b'\0',o)].decode('latin1')
    def grupo(o):
        n=U('I',o+4)[0];return [(st(o+U('I',o+8+16*i+8)[0]),o+U('I',o+8+16*i+12)[0]) for i in range(1,n+1)]
    return {k:dict(grupo(o)) for k,o in grupo(r+8)}
