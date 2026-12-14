"""Inspect the actual archives and their payloads without running macOS code."""
import hashlib
import io
import plistlib
import struct
import tarfile
import zipfile
from pathlib import Path
from PIL import Image

out=Path('dist/v11')
stage=Path('dist/stage')
prefix='La-Part-du-silence-1.1.0'
name='La Part du silence'
notices=[p.relative_to(stage/'Notices').as_posix() for p in (stage/'Notices').rglob('*') if p.is_file()]
assert {'README.txt','CREDITS.md','licenses/Caveat.txt','licenses/GODOT_LICENSE.txt','licenses/FONT_LICENSE.txt','licenses/eSpeak-NG.txt'} <= set(notices)

def check_pack(pck):
    magic,fmt,major,minor,patch,flags,base,directory=struct.unpack_from('<4s5I2Q',pck)
    assert (magic,fmt,major,minor,patch)==(b'GDPC',4,4,8,0) and flags==2
    count,=struct.unpack_from('<I',pck,directory)
    i=directory+4
    files=set()
    for _ in range(count):
        size,=struct.unpack_from('<I',pck,i)
        i+=4
        file=pck[i:i+size].rstrip(b'\0').decode()
        i+=size
        offset,length,checksum,opts=struct.unpack_from('<QQ16sI',pck,i)
        i+=36
        start=base+offset
        assert opts==0 and start+length<=directory
        assert hashlib.md5(pck[start:start+length]).digest()==checksum, file
        files.add(file)
    assert len(files)==count and {'data/rooms.json','project.binary','hall.tscn.remap','scripts/game.gdc'}<=files
    print('PASS Godot 4.8 PCK, directory, sizes and checksums for',count,'files')

def pe(data):
    start=struct.unpack_from('<I',data,60)[0]
    assert data[start:start+6]==b'PE\x00\x00\x64\x86'
    for text in [name,'1.1.0.0']:
        assert text.encode('utf-16le') in data
    sections=struct.unpack_from('<H',data,start+6)[0]
    i=start+24+struct.unpack_from('<H',data,start+20)[0]
    for j in range(sections):
        if data[i:i+5]==b'.rsrc':
            rva,_,pos=struct.unpack_from('<III',data,i+12)
            break
        i+=40
    def entries(offset):
        n1,n2=struct.unpack_from('<HH',data,pos+offset+12)
        return dict(struct.iter_unpack('<II',data[pos+offset+16:pos+offset+16+(n1+n2)*8]))
    offset=entries(0)[14]
    for _ in range(2):
        offset=next(iter(entries(offset&0x7fffffff).values()))
    group=struct.unpack_from('<I',data,pos+offset)[0]+pos-rva
    count=struct.unpack_from('<H',data,group+4)[0]
    icons=[data[group+6+14*j] or 256 for j in range(count)]
    assert {16,32,48,256}<=set(icons)
    print('PASS PE x64, name and version, icons',icons)

with zipfile.ZipFile(out/(prefix+'-macOS-universal.zip')) as z:
    assert z.testzip() is None and set(notices)<=set(z.namelist())
    folder=name+'.app/Contents/'
    meta=plistlib.loads(z.read(folder+'Info.plist'))
    assert meta['CFBundleExecutable']==meta['CFBundleName']==name
    assert meta['CFBundleShortVersionString']==meta['CFBundleVersion']=='1.1.0'
    assert meta['CFBundleIdentifier']=='fr.sorne.silence'
    sizes=Image.open(io.BytesIO(z.read(folder+'Resources/'+meta['CFBundleIconFile']))).info['sizes']
    assert {16,32,128,256,512,1024}<={s*scale for s,_,scale in sizes}
    exe=folder+'MacOS/'+name
    assert z.getinfo(exe).external_attr>>16 & 0o111
    binary=z.read(exe)
    assert struct.unpack_from('>2I',binary)==(0xcafebabe,2)
    cpus=set()
    for n in range(2):
        cpu,subtype,offset,length,align=struct.unpack_from('>5I',binary,8+n*20)
        assert offset+length<=len(binary)
        assert struct.unpack_from('<II',binary,offset)==(0xfeedfacf,cpu)
        cpus.add(cpu)
    assert cpus=={0x0100000c,0x01000007}
    print('PASS macOS plist, ICNS 16–1024, mode and Mach-O arm64 + x86_64, notices')
    check_pack(z.read(folder+'Resources/'+name+'.pck'))
with zipfile.ZipFile(out/(prefix+'-Windows-x64.zip')) as z:
    assert z.testzip() is None and set(notices)<=set(z.namelist())
    for item in ['Sorne.exe','Sorne.pck']:
        assert z.read(item)==(stage/'Windows'/item).read_bytes()
    print('PASS Windows ZIP, identical to tested export, notices')
    pe(z.read('Sorne.exe'))
    check_pack(z.read('Sorne.pck'))
pe((out/(prefix+'-Windows-Setup.exe')).read_bytes())
with tarfile.open(out/(prefix+'-Linux-x86_64.tar.gz')) as tar:
    assert all(prefix+'/'+item in tar.getnames() for item in notices+['sorne.desktop'])
    exe=tar.getmember(prefix+'/Sorne.x86_64')
    assert exe.mode & 0o111
    assert tar.extractfile(exe).read()==(stage/'Linux/Sorne.x86_64').read_bytes()
    print('PASS tar.gz, executable identical to tested export, notices')
