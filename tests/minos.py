"""Affiche le macOS minimum déclaré par un binaire Mac (LC_BUILD_VERSION ou LC_VERSION_MIN_MACOSX).
Sort en erreur si le fichier n'en déclare pas : un contrôle qui ne mesure rien ne doit pas passer."""
import struct, sys

def minos(data, off=0):
    magic = struct.unpack_from("<I", data, off)[0]
    if magic in (0xFEEDFACF, 0xFEEDFACE):  # Mach-O 64 ou 32 bits
        ncmds = struct.unpack_from("<I", data, off + 16)[0]
        p = off + (32 if magic == 0xFEEDFACF else 28)
        for _ in range(ncmds):
            cmd, size = struct.unpack_from("<II", data, p)
            if cmd == 0x32:  # LC_BUILD_VERSION : platform, minos
                return struct.unpack_from("<I", data, p + 12)[0]
            if cmd == 0x24:  # LC_VERSION_MIN_MACOSX : version
                return struct.unpack_from("<I", data, p + 8)[0]
            p += size
        return None
    if struct.unpack_from(">I", data, off)[0] == 0xCAFEBABE:  # binaire universel : le plus exigeant
        n = struct.unpack_from(">I", data, off + 4)[0]
        found = [minos(data, struct.unpack_from(">IIIII", data, off + 8 + 20 * i)[2]) for i in range(n)]
        found = [v for v in found if v is not None]
        return max(found) if found else None
    return None

v = minos(open(sys.argv[1], "rb").read())
if v is None:
    sys.exit(f"{sys.argv[1]} : aucun macOS minimum déclaré")
print(f"{v >> 16}.{(v >> 8) & 0xFF}")
